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
| 2026-03-13-003 | 2026-03-13 | decided | [MVP access model with invite-only onboarding, signed links, and retention rules](./2026-03-13-003-mvp-access-model-and-invite-only-onboarding.md) |
| 2026-03-13-004 | 2026-03-13 | superseded | [REST-first API contract and deferred S3 compatibility](./2026-03-13-004-rest-first-api-contract-and-defer-s3-compatibility.md) |
| 2026-03-14-001 | 2026-03-14 | decided | [HTML-first interface strategy for MVP with deferred full REST API implementation](./2026-03-14-001-html-first-interface-and-defer-rest-api-implementation.md) |
| 2026-03-14-002 | 2026-03-14 | decided | [Feature-oriented Stimulus structure and internal UI endpoint template for HTML-first MVP](./2026-03-14-002-html-first-stimulus-structure-and-ui-endpoints-template.md) |
| 2026-03-14-003 | 2026-03-14 | decided | [MVP file browser visual direction and navigation architecture](./2026-03-14-003-mvp-file-browser-visual-and-navigation-architecture.md) |
| 2026-03-14-004 | 2026-03-14 | decided | [Separate Folder model and real DB data in FilesController](./2026-03-14-004-folder-model-and-real-file-browser-data.md) |
| 2026-03-14-005 | 2026-03-14 | decided | [Activate importmap-rails + stimulus-rails JS pipeline](./2026-03-14-005-stimulus-js-pipeline-activation.md) |
| 2026-03-14-006 | 2026-03-14 | decided | [File download and upload: MVC approach and serving strategy](./2026-03-14-006-file-download-and-upload-mvc.md) |
| 2026-03-15-001 | 2026-03-15 | decided | [Caddy as reverse proxy product](./2026-03-15-001-caddy-as-reverse-proxy-product.md) |
| 2026-03-17-001 | 2026-03-17 | decided | [Folder creation form: full-page form approach](./2026-03-17-001-folder-creation-form-design.md) |

## Notes

- These ADRs define and evolve the project architecture baseline.
- Implemented code diagrams are tracked in `docs/uml/`.
