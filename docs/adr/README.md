# ADR Index

This directory captures the initial architectural baseline for the personal cloud project.

| ADR | Date | Status | Decision |
| --- | --- | --- | --- |
| 2026-03-12-001 | 2026-03-12 | decided | [Hybrid Rails and Jellyfin architecture](./2026-03-12-001-hybrid-rails-and-jellyfin-architecture.md) |
| 2026-03-12-002 | 2026-03-12 | decided | [Mixed deployment: Docker for Rails, native Jellyfin](./2026-03-12-002-mixed-deployment-docker-for-rails-native-jellyfin.md) |
| 2026-03-12-003 | 2026-03-12 | decided | [Secure public exposure via reverse proxy](./2026-03-12-003-secure-public-exposure-via-reverse-proxy.md) |
| 2026-03-12-004 | 2026-03-12 | decided | [Backup-first single-disk storage baseline](./2026-03-12-004-backup-first-single-disk-storage-baseline.md) |
| 2026-03-12-005 | 2026-03-12 | decided | [Rails Active Storage with application-level ACLs](./2026-03-12-005-rails-active-storage-and-acl-metadata.md) |
| 2026-03-12-006 | 2026-03-12 | decided | [Windows network drive compatibility through WebDAV](./2026-03-12-006-windows-network-drive-via-webdav-compatibility.md) |
| 2026-03-13-001 | 2026-03-13 | decided | [Server-side torrent ingestion to shared storage](./2026-03-13-001-server-side-torrent-ingestion-to-shared-storage.md) |
| 2026-03-13-002 | 2026-03-13 | decided | [Origin connectivity via Tailscale between VPS and Mac](./2026-03-13-002-origin-connectivity-via-tailscale-between-vps-and-mac.md) |

## Notes

- These ADRs describe the target starting architecture before application code exists.
- UML documentation is intentionally deferred until there is implemented code to document.
