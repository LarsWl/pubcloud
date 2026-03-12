# ADR: Expose services through a secure reverse proxy with separate public entry points

- Date: 2026-03-12
- Status: decided
- Group: security

## Issue
The personal cloud and media services must be reachable over the internet by trusted users, but they will be hosted from a personal MacBook on a home network. The exposure strategy must balance convenience for family devices with reasonable security and operational control.

## Decision
Publish the system through an HTTPS reverse proxy using separate public subdomains for the cloud app and the media server, with the home-hosted services treated as protected origins rather than directly exposed endpoints.

Phase-one exposure model:

- `cloud.<domain>` for the Rails application
- `media.<domain>` for Jellyfin
- TLS termination at the public proxy
- reverse proxy configuration stored in this repository under an infrastructure-focused path such as `infra/reverse-proxy/`
- reverse proxy deployed on the public server with its own `docker compose` stack
- only web traffic exposed publicly
- no direct SMB, AFP, NFS, or raw database/service ports on the internet
- stronger protection for admin access, such as IP allowlisting, VPN-only admin access, or equivalent controls

## Assumptions
- A public domain and proxy-capable infrastructure are already available.
- Family users need browser and app-based access without always using a VPN.
- The user is willing to manage DNS and certificates as part of self-hosting.

## Constraints
- The origin host is on a home network and may not be as stable as a datacenter-hosted server.
- Public internet exposure increases attack surface and requires deliberate boundary design.
- Client applications for Jellyfin expect normal HTTPS access to the media server.

## Positions
Viable alternatives considered.

### Position 1: Directly expose the home MacBook through router port forwarding
Map public ports from the home router straight to the Mac-hosted services.

### Position 2: Reverse proxy with protected origin connectivity
Use a public proxy or tunnel endpoint and keep the home-hosted services behind that controlled edge.

### Position 3: VPN-only access for all usage
Require every user and device to connect over VPN before using any service.

## Argument
Position 2 is the best balance for this use case. It offers the convenience needed for family access on phones and TVs while still centralizing TLS, DNS, and edge protection in one place. Position 1 creates a larger direct attack surface against a home laptop and is less forgiving operationally. Position 3 would be the most restrictive, but it adds friction for non-technical users and weakens the goal of easy household access. The reverse-proxy approach keeps the public interface simple without forcing all trust and security concerns onto the laptop itself.

## Implications
- DNS, TLS renewal, and proxy configuration become first-class operational concerns.
- The system needs an origin connectivity strategy from the proxy to the home host.
- Public endpoints must be monitored and patched because the project is internet-facing.
- Admin and observability access should be more restricted than normal user traffic.
- The repository will contain both application code and deployment code, so environment-specific secrets must stay out of version control.
- The public proxy can evolve independently from the home-hosted application services while staying versioned alongside them.

## Related Decisions
- [2026-03-12-001-hybrid-rails-and-jellyfin-architecture.md](./2026-03-12-001-hybrid-rails-and-jellyfin-architecture.md)
- [2026-03-12-005-rails-active-storage-and-acl-metadata.md](./2026-03-12-005-rails-active-storage-and-acl-metadata.md)
- [2026-03-12-002-mixed-deployment-docker-for-rails-native-jellyfin.md](./2026-03-12-002-mixed-deployment-docker-for-rails-native-jellyfin.md)
- [2026-03-12-006-windows-network-drive-via-webdav-compatibility.md](./2026-03-12-006-windows-network-drive-via-webdav-compatibility.md)
- [2026-03-13-002-origin-connectivity-via-tailscale-between-vps-and-mac.md](./2026-03-13-002-origin-connectivity-via-tailscale-between-vps-and-mac.md)

## Related Requirements
- Access to the personal cloud through the internet
- Streaming for close users on phones and TV clients
- Authorization and access separation for shared usage
- Use of an existing domain and proxy infrastructure

## Related Artifacts
- DNS records
- Reverse proxy configuration
- TLS certificate management
- Future security runbook and origin-connectivity setup
- Future `infra/reverse-proxy/compose.yaml`
- Future `infra/reverse-proxy/` proxy config templates

## Related Principles
- Expose the minimum necessary public surface
- Centralize edge security and TLS termination
- Optimize for usable security for non-technical household users

## Notes
- The exact proxy product and tunnel mechanism are intentionally deferred; they can be selected during infrastructure implementation.
- A future ADR may decide whether admin access should be VPN-only even if end-user access stays public.
