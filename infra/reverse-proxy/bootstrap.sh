#!/usr/bin/env bash
# bootstrap.sh — Bootstrap Caddy reverse proxy on a bare Debian/Ubuntu VPS.
#
# Usage (from the repository root on the VPS):
#   bash infra/reverse-proxy/bootstrap.sh
#
# The script is idempotent: re-running it is safe and will not overwrite an
# existing .env or restart Caddy if it is already running.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ── Guards ────────────────────────────────────────────────────────────────────

check_root() {
  if [[ "$(id -u)" -ne 0 ]]; then
    echo "ERROR: Run this script as root or with sudo." >&2
    exit 1
  fi
}

check_os() {
  if [[ ! -f /etc/os-release ]]; then
    echo "ERROR: Cannot detect OS. Only Debian and Ubuntu are supported." >&2
    exit 1
  fi
  # shellcheck source=/dev/null
  source /etc/os-release
  if [[ "$ID" != "debian" && "$ID" != "ubuntu" ]]; then
    echo "ERROR: Unsupported OS '$ID'. Only Debian and Ubuntu are supported." >&2
    exit 1
  fi
}

# ── Docker ────────────────────────────────────────────────────────────────────

install_docker() {
  if command -v docker &>/dev/null; then
    echo "✓ Docker already installed ($(docker --version))"
    return
  fi
  echo "→ Installing Docker..."
  curl -fsSL https://get.docker.com | sh
  systemctl enable --now docker
  echo "✓ Docker installed"
}

# ── Tailscale ─────────────────────────────────────────────────────────────────

install_tailscale() {
  if command -v tailscale &>/dev/null; then
    echo "✓ Tailscale already installed ($(tailscale version | head -1))"
    return
  fi
  echo "→ Installing Tailscale..."
  curl -fsSL https://tailscale.com/install.sh | sh
  echo "✓ Tailscale installed"
}

setup_tailscale() {
  local status
  status="$(tailscale status --json 2>/dev/null | grep -o '"BackendState":"[^"]*"' | cut -d'"' -f4 || true)"

  if [[ "$status" == "Running" ]]; then
    echo "✓ Tailscale already authenticated"
    return
  fi

  echo "→ Starting Tailscale authentication..."
  tailscale up
  echo ""
  echo "Complete authentication in the browser or admin console, then press Enter."
  read -r

  status="$(tailscale status --json 2>/dev/null | grep -o '"BackendState":"[^"]*"' | cut -d'"' -f4 || true)"
  if [[ "$status" != "Running" ]]; then
    echo "ERROR: Tailscale is not running after authentication. Check 'tailscale status'." >&2
    exit 1
  fi
  echo "✓ Tailscale connected"
}

suggest_tailscale_upstream() {
  # Try to find a macOS peer in the tailnet to suggest as upstream.
  local macos_ip
  macos_ip="$(tailscale status 2>/dev/null \
    | awk '/macos/ { print $1; exit }' || true)"
  if [[ -n "$macos_ip" ]]; then
    echo "$macos_ip"
  fi
}

# ── Environment ───────────────────────────────────────────────────────────────

collect_env() {
  local env_file="$SCRIPT_DIR/.env"

  if [[ -f "$env_file" ]]; then
    echo "✓ .env already exists — skipping interactive setup"
    echo "  Edit $env_file manually if you need to change values."
    return
  fi

  echo ""
  echo "━━━ Configure reverse proxy ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

  read -rp "  Public domain (without subdomain, e.g. example.com): " DOMAIN
  read -rp "  ACME email for Let's Encrypt: " ACME_EMAIL

  local suggested_ip
  suggested_ip="$(suggest_tailscale_upstream)"
  local upstream_hint=""
  if [[ -n "$suggested_ip" ]]; then
    upstream_hint=" [detected macOS peer: $suggested_ip]"
  fi

  read -rp "  Tailscale IP or MagicDNS hostname of the Mac$upstream_hint: " MAC_HOST

  RAILS_UPSTREAM="http://${MAC_HOST}:3000"
  JELLYFIN_UPSTREAM="http://${MAC_HOST}:8096"

  cat > "$env_file" <<EOF
DOMAIN=${DOMAIN}
ACME_EMAIL=${ACME_EMAIL}
RAILS_UPSTREAM=${RAILS_UPSTREAM}
JELLYFIN_UPSTREAM=${JELLYFIN_UPSTREAM}
EOF

  echo "✓ .env written to $env_file"
}

# ── Caddy ─────────────────────────────────────────────────────────────────────

start_caddy() {
  cd "$SCRIPT_DIR"

  local running
  running="$(docker compose ps --status running --quiet 2>/dev/null || true)"

  if [[ -n "$running" ]]; then
    echo "✓ Caddy is already running"
    return
  fi

  echo "→ Starting Caddy..."
  docker compose up -d
  echo "✓ Caddy started"
}

verify() {
  cd "$SCRIPT_DIR"
  echo ""
  echo "━━━ Status ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  docker compose ps
  echo ""
  docker compose logs --tail=20 caddy

  # shellcheck source=/dev/null
  source "$SCRIPT_DIR/.env" 2>/dev/null || true
  if [[ -n "${DOMAIN:-}" ]]; then
    echo ""
    echo "━━━ Next steps ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "  1. Ensure DNS A records point to this VPS:"
    echo "       cloud.${DOMAIN}  →  $(curl -sf https://ipinfo.io/ip 2>/dev/null || echo '<this VPS public IP>')"
    echo "       media.${DOMAIN}  →  same"
    echo "  2. Verify the Rails health check:"
    echo "       curl -sv https://cloud.${DOMAIN}/up"
    echo "  3. When everything is working, remove the acme_ca staging line from Caddyfile"
    echo "     and run: docker compose up -d --force-recreate"
    echo ""
    echo "  ⚠  Do NOT run 'docker compose down -v' — it deletes the caddy_data volume"
    echo "     which contains the TLS certificates."
  fi
}

# ── Main ──────────────────────────────────────────────────────────────────────

main() {
  echo "━━━ pubcloud reverse proxy bootstrap ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  check_root
  check_os
  install_docker
  install_tailscale
  setup_tailscale
  collect_env
  start_caddy
  verify
}

main "$@"
