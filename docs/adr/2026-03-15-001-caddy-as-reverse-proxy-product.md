# ADR: Use Caddy as the reverse proxy product

- Date: 2026-03-15
- Status: decided
- Group: infrastructure

## Issue

ADR-003 decided to publish the system through an HTTPS reverse proxy on a public VPS, and ADR-013-002 decided to use Tailscale for private origin connectivity. Both ADRs explicitly deferred the choice of reverse proxy product to implementation time. The product must now be selected and the infrastructure created.

## Decision

Use **Caddy 2** as the reverse proxy product, deployed as a single Docker container on the VPS using a dedicated Docker Compose stack in `infra/reverse-proxy/`. Caddy manages TLS certificates automatically through ACME/Let's Encrypt with no secondary containers or scheduled jobs.

Phase-one configuration:

- `caddy:2-alpine` Docker image with `restart: unless-stopped`
- `network_mode: host` so Caddy can reach the Tailscale interface without extra routing configuration
- `caddy_data` Docker volume for ACME certificate persistence across container updates
- `cloud.<domain>` → Rails upstream on Mac's Tailscale address, port 3000
- `media.<domain>` → Jellyfin upstream on Mac's Tailscale address, port 8096
- Unlimited request body size on the Rails site to support large Active Storage uploads
- Generous write timeout (300 s) for slow mobile uploads; no read/response-header timeout for large downloads
- `X-Real-IP` header forwarded; `X-Forwarded-For` and `X-Forwarded-Proto` set by Caddy automatically

## Assumptions

- The VPS runs Debian or Ubuntu Linux with Docker available.
- Tailscale is installed and authenticated on both the VPS and the Mac before Caddy is started.
- DNS A records for `cloud.<domain>` and `media.<domain>` point to the VPS public IP before the first Caddy startup.
- Let's Encrypt can reach port 80 on the VPS for ACME HTTP-01 challenges.

## Constraints

- The proxy product must not require secondary containers for TLS renewal.
- Tailscale runs on the VPS host, not in Docker, so the proxy must be able to reach the `100.x.y.z` tailnet range from within its container.
- Operational complexity must stay low — suitable for a personal project maintained by one person.

## Positions

Viable alternatives considered.

### Position 1: Caddy 2

Single binary, automatic ACME with zero configuration, all HTTP methods pass through transparently, simple declarative Caddyfile DSL.

### Position 2: Nginx + Certbot

Widely known, but requires a separate Certbot container and either a cron job or ACME companion sidecar for certificate renewal. More configuration surface for the same routing topology.

### Position 3: Traefik

Designed for label-driven dynamic routing in environments where the proxy and application containers share a host. Its strengths are irrelevant here: the proxy is on a VPS and the origins are on a separate Mac over Tailscale. Label-based service discovery does not apply to this topology.

## Argument

Position 1 is the best match for the project's operational constraints. Caddy handles the full TLS lifecycle (issuance, renewal, storage) as a single process with no external dependencies, which eliminates the certbot-container-plus-cron complexity of Position 2. Compared with Position 3, Caddy's static Caddyfile model is a natural fit for a fixed two-upstream topology and avoids Traefik's label-routing machinery that adds no value when origins live on a separate host. The entire proxy configuration for this project fits in ~35 lines of Caddyfile.

## Implications

- The `caddy_data` Docker volume stores TLS certificates and must be preserved across container updates. Running `docker compose down -v` would delete it and force certificate re-issuance.
- ACME staging (`acme_ca` directive) should be used on the first deployment to verify DNS and connectivity before production certificate issuance, to avoid Let's Encrypt rate limits.
- `config.assume_ssl = true` must be set in Rails `production.rb` so that `ActionDispatch::SSL` treats all requests as HTTPS (Caddy terminates TLS and forwards plain HTTP over the Tailscale network).
- `config.hosts` must be set in Rails `production.rb` to enable DNS rebinding protection.
- A bootstrap script (`infra/reverse-proxy/bootstrap.sh`) handles first-time VPS setup: Docker installation, Tailscale authentication, interactive `.env` collection, and Caddy startup.

## Related Decisions

- [2026-03-12-003-secure-public-exposure-via-reverse-proxy.md](./2026-03-12-003-secure-public-exposure-via-reverse-proxy.md)
- [2026-03-13-002-origin-connectivity-via-tailscale-between-vps-and-mac.md](./2026-03-13-002-origin-connectivity-via-tailscale-between-vps-and-mac.md)

## Related Requirements

- HTTPS access to the Rails application from the public internet
- Streaming access to Jellyfin for family users on phones and TVs
- Low operational overhead for a single-operator personal project
- Large file upload support through Active Storage

## Related Artifacts

- `infra/reverse-proxy/compose.yaml`
- `infra/reverse-proxy/Caddyfile`
- `infra/reverse-proxy/.env.example`
- `infra/reverse-proxy/bootstrap.sh`
- `config/environments/production.rb` — `assume_ssl` and `config.hosts` changes
- `docs/implementation/2026-03-15-reverse-proxy-setup.md`

## Related Principles

- Choose the lowest-operational-overhead solution that satisfies the architecture
- Keep the public interface simple without forcing trust and security concerns onto the origin host
- Expose the minimum necessary public surface

## Notes

- The staging ACME CA URL for testing is `https://acme-staging-v02.api.letsencrypt.org/directory`. It issues untrusted certificates but has much higher rate limits.
- Caddy's `request_body { max_size 0 }` disables the default body size limit. Any upload size restrictions should be enforced at the Rails layer.
- A future ADR may address IP allowlisting for admin routes or VPN-only admin access. The Caddyfile structure supports adding a `@admin_routes` matcher to the `cloud.{$DOMAIN}` block without restructuring.
