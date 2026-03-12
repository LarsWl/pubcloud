# ADR: Use Tailscale for origin connectivity between the public VPS and the home Mac

- Date: 2026-03-13
- Status: decided
- Group: integration

## Issue
The reverse proxy will run on a public VPS, while the application and media services run on a MacBook M1 in a home network. The home internet connection may not have a static public IP address, and it may also sit behind NAT or CGNAT. The architecture needs a stable and secure way for the public reverse proxy to reach the Rails and Jellyfin origins on the Mac without depending on inbound connectivity to the home router.

## Decision
Use `Tailscale` as the private connectivity layer between the public VPS and the home MacBook. The reverse proxy on the VPS will connect to the home-hosted origins over the Tailscale network using a stable tailnet IP or `MagicDNS` hostname instead of the home's public internet address.

Phase-one direction:

- install Tailscale on the public VPS
- install Tailscale on the MacBook host
- join both nodes to the same tailnet
- configure the reverse proxy upstreams to use the Mac's Tailscale address or `MagicDNS` name
- keep the MacBook origin private and do not require direct inbound exposure from the public internet

## Assumptions
- A public VPS is available and will remain the internet-facing edge for `cloud.<domain>` and `media.<domain>`.
- Running a lightweight connectivity agent on both the VPS and the MacBook is acceptable.
- The home host can make outbound connections to the internet even if inbound connectivity is unstable or unavailable.
- HTTP-level client identity can be preserved at the proxy layer through normal reverse-proxy headers.

## Constraints
- The home MacBook may not have a static public IP address.
- The home connection may be behind NAT or CGNAT.
- The architecture already assumes a self-managed reverse proxy on a VPS rather than delegating the entire public edge to a third-party ingress product.
- The solution must remain practical for a personal project with low operational overhead.

## Positions
Viable alternatives considered.

### Position 1: Dynamic DNS plus direct port forwarding to the home Mac
Expose the home services directly through the router, update a DNS record whenever the home's public IP changes, and let the public reverse proxy connect over the open internet.

### Position 2: Cloudflare Tunnel directly from the home Mac
Run `cloudflared` on the Mac and let Cloudflare provide the external ingress path without depending on a public home IP.

### Position 3: Tailscale private overlay between the VPS and the home Mac
Use a private mesh network so the VPS can reach the Mac through a stable private address over outbound-established connectivity.

### Position 4: Self-managed WireGuard tunnel between the VPS and the home Mac
Build and maintain the private connectivity path directly with WireGuard and custom routing or DNS.

## Argument
Position 3 is the best fit for the current architecture. It preserves the existing decision to keep a self-managed reverse proxy on the VPS, while avoiding the operational fragility of depending on the home's public IP address or inbound port forwarding. Tailscale documentation states that devices receive stable tailnet IP addresses and can be reached by `MagicDNS` names, which is exactly what the VPS needs for reliable upstream configuration. Compared with Position 1, it avoids exposing the home origin directly to the internet and is much more resilient to dynamic IP changes and CGNAT. Compared with Position 2, it does not replace the chosen VPS-based edge model with a different ingress architecture. Compared with Position 4, it delivers the benefits of WireGuard-based private connectivity with less manual network engineering, which is a better match for a personal project.

## Implications
- The reverse proxy configuration must target private tailnet addresses or names instead of public home-network addresses.
- The MacBook and the VPS both depend on Tailscale availability for end-to-end connectivity.
- Health checks and runbooks should include tunnel status verification because loss of the overlay breaks access even when the services themselves are healthy.
- Admin access patterns can later reuse the same private network instead of adding more public exposure.
- If the project later migrates to a dedicated Linux host with a stable public IP, this decision can be revisited.

## Related Decisions
- [2026-03-12-001-hybrid-rails-and-jellyfin-architecture.md](./2026-03-12-001-hybrid-rails-and-jellyfin-architecture.md)
- [2026-03-12-002-mixed-deployment-docker-for-rails-native-jellyfin.md](./2026-03-12-002-mixed-deployment-docker-for-rails-native-jellyfin.md)
- [2026-03-12-003-secure-public-exposure-via-reverse-proxy.md](./2026-03-12-003-secure-public-exposure-via-reverse-proxy.md)
- [2026-03-12-004-backup-first-single-disk-storage-baseline.md](./2026-03-12-004-backup-first-single-disk-storage-baseline.md)

## Related Requirements
- Internet-facing access through a public reverse proxy
- Home-hosted origin services on a MacBook M1
- No dependency on a static public IP for the home network
- Low operational complexity suitable for a personal self-hosted project

## Related Artifacts
- Future `infra/reverse-proxy/` upstream configuration
- Tailscale installation and bootstrap notes for the VPS and Mac
- Operational runbook for connectivity checks and recovery
- Future deployment documentation for edge-to-origin routing

## Related Principles
- Keep home-hosted origins private whenever possible
- Prefer outbound-established private connectivity over inbound exposure
- Choose the lowest-operational-overhead solution that satisfies the architecture

## Notes
- Tailscale documentation states that devices receive stable `100.x.y.z` tailnet IP addresses that stay the same while the node remains registered.
- Tailscale documentation also states that `MagicDNS` can automatically register DNS names for devices in the tailnet, which keeps reverse-proxy upstreams readable.
- Cloudflare Tunnel remains a viable future alternative if the project later decides to replace the self-managed VPS edge with a Cloudflare-managed ingress model.
