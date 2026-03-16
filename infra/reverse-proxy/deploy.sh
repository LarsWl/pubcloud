#!/usr/bin/env bash
# deploy.sh — Connect Tailscale on Mac and start Caddy on VPS.
# Run this after turning off any conflicting VPN.
set -euo pipefail

VPS_IP="91.217.81.72"
VPS_USER="root"
VPS_PASS="kXoIj11fm8Gb"
INFRA_DIR="/opt/pubcloud/infra/reverse-proxy"

echo "━━━ Step 1: Connect Tailscale on Mac ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
tailscale up 2>/dev/null || true

echo "→ Waiting for Tailscale to get an IP..."
for i in $(seq 1 15); do
  MAC_TS_IP="$(tailscale ip 2>/dev/null | head -1 || true)"
  if [[ -n "$MAC_TS_IP" ]]; then
    echo "✓ Mac Tailscale IP: $MAC_TS_IP"
    break
  fi
  sleep 2
done

if [[ -z "${MAC_TS_IP:-}" ]]; then
  echo "ERROR: Tailscale did not get an IP in time. Check that VPN is off and re-run." >&2
  exit 1
fi

echo ""
echo "━━━ Step 2: Verify VPS can reach Mac via Tailscale ━━━━━━━━━━━━━━━━━━━"
sshpass -p "$VPS_PASS" ssh -o StrictHostKeyChecking=no "$VPS_USER@$VPS_IP" \
  "tailscale ping $MAC_TS_IP 2>&1 || echo 'ping failed — check Tailscale on both ends'"

echo ""
echo "━━━ Step 3: Start Caddy on VPS ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
sshpass -p "$VPS_PASS" ssh -o StrictHostKeyChecking=no "$VPS_USER@$VPS_IP" "
  cd $INFRA_DIR
  docker compose up -d
  echo ''
  docker compose ps
  echo ''
  echo '--- Last 20 lines of Caddy log ---'
  docker compose logs --tail=20 caddy
"

echo ""
echo "━━━ Done ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  If DNS for eshcloud.ru has propagated, check: curl -sv https://cloud.eshcloud.ru/up"
echo "  If DNS is not ready yet, test by IP:          curl -sv http://$VPS_IP"
