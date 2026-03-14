# Reverse Proxy Setup: Caddy on VPS with Tailscale

- Date: 2026-03-15
- ADR: [2026-03-15-001-caddy-as-reverse-proxy-product.md](../adr/2026-03-15-001-caddy-as-reverse-proxy-product.md)

## Overview

The reverse proxy runs as a single Caddy container on a public VPS. Caddy terminates TLS and forwards traffic to the Rails app and Jellyfin over the private Tailscale network.

```
Internet
  │
  ├── cloud.<domain>  ─── HTTPS ──► Caddy (VPS)
  │                                    │ HTTP over Tailscale (100.x.y.z:3000)
  │                                    └──────────────────────────────► Rails (Mac)
  │
  └── media.<domain>  ─── HTTPS ──► Caddy (VPS)
                                       │ HTTP over Tailscale (100.x.y.z:8096)
                                       └──────────────────────────────► Jellyfin (Mac)
```

## Files

| File | Purpose |
|---|---|
| `infra/reverse-proxy/compose.yaml` | Docker Compose stack for Caddy on the VPS |
| `infra/reverse-proxy/Caddyfile` | Caddy routing and TLS configuration |
| `infra/reverse-proxy/.env.example` | Environment variable template |
| `infra/reverse-proxy/bootstrap.sh` | One-command VPS bootstrap script |

## First-Time Setup

### Option A: Bootstrap script (recommended for a bare VPS)

```bash
# On the VPS (as root or with sudo)
git clone <repo-url> pubcloud
cd pubcloud
sudo bash infra/reverse-proxy/bootstrap.sh
```

The script:
1. Installs Docker and Tailscale if not present
2. Authenticates Tailscale (`tailscale up`) — follow the auth URL
3. Interactively collects `DOMAIN`, `ACME_EMAIL`, and Mac's Tailscale address
4. Writes `.env` and starts Caddy
5. Prints next steps

### Option B: Manual setup

```bash
# 1. Install Docker
curl -fsSL https://get.docker.com | sh

# 2. Install and authenticate Tailscale
curl -fsSL https://tailscale.com/install.sh | sh
tailscale up

# 3. Configure environment
cd infra/reverse-proxy
cp .env.example .env
$EDITOR .env   # fill in DOMAIN, ACME_EMAIL, RAILS_UPSTREAM, JELLYFIN_UPSTREAM

# 4. Start with staging ACME first (avoids rate limits during setup)
# Uncomment acme_ca line in Caddyfile, then:
docker compose up -d

# 5. Once DNS and connectivity are verified, switch to production ACME:
# Comment out acme_ca line in Caddyfile, then:
docker compose up -d --force-recreate
```

## Prerequisites Checklist

Before starting Caddy:

- [ ] VPS running Debian or Ubuntu
- [ ] Tailscale installed and authenticated on the VPS (`tailscale status` shows Running)
- [ ] Tailscale installed and authenticated on the Mac
- [ ] Both nodes in the same tailnet — VPS can ping the Mac: `ping <mac-tailscale-ip>`
- [ ] DNS A records created and propagated:
  - `cloud.<domain>` → VPS public IP
  - `media.<domain>` → VPS public IP
- [ ] Port 80 and 443 open on the VPS (for ACME HTTP-01 challenge and HTTPS traffic)

## Environment Variables

| Variable | Example | Description |
|---|---|---|
| `DOMAIN` | `example.com` | Public domain without subdomain |
| `ACME_EMAIL` | `you@example.com` | Let's Encrypt registration email |
| `RAILS_UPSTREAM` | `http://100.x.y.z:3000` | Rails origin over Tailscale |
| `JELLYFIN_UPSTREAM` | `http://100.x.y.z:8096` | Jellyfin origin over Tailscale |

Use the Mac's stable tailnet IP (`100.x.y.z`) or MagicDNS hostname. Find it with:

```bash
tailscale status   # on the VPS — look for the Mac node
```

## Verification

```bash
# 1. Health check — Rails responds through the proxy
curl -sv https://cloud.DOMAIN/up 2>&1 | grep -E "< HTTP|< X-"
# Expected: HTTP/2 200, X-Forwarded-Proto: https in the response

# 2. Large upload — proxy does not reject with 413
dd if=/dev/urandom of=/tmp/test50mb bs=1M count=50
curl -X POST https://cloud.DOMAIN/files \
  -F "stored_file[file]=@/tmp/test50mb" -v
# Expected: 302 or 401 from Rails, not 413 from Caddy
```

## Operations and Recovery

### Check Caddy status

```bash
cd infra/reverse-proxy
docker compose ps
docker compose logs --tail=50 caddy
```

### Check Tailscale connectivity

```bash
tailscale status          # must show Mac as online
tailscale ping <mac-ip>   # round-trip time to the Mac
```

### Service is unreachable

1. Check Caddy: `docker compose ps` and `docker compose logs caddy`
2. Check Tailscale on VPS: `tailscale status`
3. Check Rails on Mac: `docker compose ps` (in the pubcloud directory on the Mac)
4. Check Jellyfin on Mac: `brew services list | grep jellyfin` or check system tray

### TLS certificate issues

Caddy renews certificates automatically at 30 days before expiry. If renewal fails:
- Check that port 80 is open (`curl http://cloud.DOMAIN`)
- Check Caddy logs for ACME errors
- If the `caddy_data` volume was accidentally deleted, Caddy re-requests certificates on the next start

### Certificate volume safety

**Never run `docker compose down -v`** — the `-v` flag deletes the `caddy_data` volume, which contains the TLS certificates. Use `docker compose down` without flags.

### Update Caddy image

```bash
cd infra/reverse-proxy
docker compose pull
docker compose up -d --force-recreate
```

The `caddy_data` volume persists across image updates.

## Rails Production Configuration

Two settings in `config/environments/production.rb` depend on this proxy:

- `config.assume_ssl = true` — tells Rails that all requests arrive over HTTPS even though Caddy forwards plain HTTP over Tailscale. Required for correct cookie `Secure` flag and HSTS headers.
- `config.hosts = ["cloud.#{ENV.fetch('DOMAIN', 'localhost')}"]` — DNS rebinding protection; rejects requests with unexpected `Host` headers. Set `DOMAIN` in the Rails environment.

Both settings are already applied in the current `production.rb`.
