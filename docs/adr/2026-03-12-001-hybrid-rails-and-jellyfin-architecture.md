# ADR: Use a hybrid Rails and Jellyfin architecture

- Date: 2026-03-12
- Status: decided
- Group: integration

## Issue
The project must provide a personal cloud for file storage and a media experience for films and music, accessible over the internet for a small circle of trusted users. The user wants to build a custom Ruby on Rails web application, but also needs reliable streaming on Android TV, Android, and iPhone without spending months building media playback, indexing, and transcoding from scratch.

## Decision
Adopt a hybrid architecture:

- a custom Ruby on Rails application for authentication, file upload/download, sharing, and access control
- Jellyfin as the dedicated open-source media server for cataloging and streaming movies and music
- a shared storage area on the host for media files and application-managed files
- an HTTPS reverse proxy that exposes separate public entry points for the cloud app and the media server

## Assumptions
- The system is intended for personal use and close family, not for public multi-tenant SaaS usage.
- Concurrent usage will remain low, likely one to a few active streams at a time.
- The MacBook M1 can stay powered, network-reachable, and attached to external storage.
- Open-source and zero-license-cost components are preferred.

## Constraints
- The primary host is a personal MacBook M1 rather than a dedicated Linux server or NAS.
- The initial storage hardware is a single 2 TB external hard drive.
- The project must support internet access through a custom domain and reverse proxy.
- The custom web application must use Ruby on Rails with ERB, Hotwire, and Stimulus.

## Positions
Viable alternatives considered.

### Position 1: Build everything in a custom Rails application
Create a Rails monolith that handles uploads, metadata, playback endpoints, media scanning, and FFmpeg-based streaming/transcoding.

### Position 2: Use a hybrid Rails plus Jellyfin architecture
Keep the custom experience in Rails for cloud workflows, and delegate media-library indexing, playback clients, and streaming behavior to Jellyfin.

### Position 3: Use an off-the-shelf cloud platform as the main product
Base the project on a ready-made personal cloud such as Nextcloud and keep custom Rails work minimal or optional.

## Argument
Position 2 wins because it keeps custom development focused on the features that are actually unique to this project: account model, file-sharing rules, storage UX, and the overall product direction. Jellyfin already solves the commodity but difficult parts of the media problem, including open-source clients for Android, Android TV, and iPhone, while remaining free software. Compared with Position 1, this materially reduces implementation effort, operational debugging, and time to first usable release. Compared with Position 3, it preserves the educational and product-building goal of creating a custom Rails application instead of mostly configuring existing software.

## Implications
- The system becomes a two-application platform rather than a single application.
- Media ingestion must follow folder conventions that Jellyfin can index reliably.
- Authentication and user management will exist in both Rails and Jellyfin unless a later SSO integration is added.
- The product roadmap can deliver useful value earlier because streaming is not implemented from scratch.

## Related Decisions
- [2026-03-12-004-backup-first-single-disk-storage-baseline.md](./2026-03-12-004-backup-first-single-disk-storage-baseline.md)
- [2026-03-12-005-rails-active-storage-and-acl-metadata.md](./2026-03-12-005-rails-active-storage-and-acl-metadata.md)
- [2026-03-12-002-mixed-deployment-docker-for-rails-native-jellyfin.md](./2026-03-12-002-mixed-deployment-docker-for-rails-native-jellyfin.md)
- [2026-03-12-003-secure-public-exposure-via-reverse-proxy.md](./2026-03-12-003-secure-public-exposure-via-reverse-proxy.md)
- [2026-03-12-006-windows-network-drive-via-webdav-compatibility.md](./2026-03-12-006-windows-network-drive-via-webdav-compatibility.md)

## Related Requirements
- Internet access to the personal cloud from outside the home network
- Streaming of movies and music on Android TV, Android, and iPhone
- Custom web application on Ruby on Rails
- Preference for open-source and free software
- Sharing with close users through authorization and access boundaries
- Windows network-drive compatibility for file access

## Related Artifacts
- Future Rails application codebase
- Future Jellyfin server configuration
- Reverse proxy configuration
- Storage directory layout and mount plan

## Related Principles
- Use mature open-source components for commodity capabilities
- Keep custom code focused on differentiating product value
- Prefer reversible early-stage decisions over premature platform building

## Notes
- A later ADR may introduce SSO or account synchronization if duplicated account management becomes painful.
- This decision intentionally optimizes for phase-one delivery rather than perfect platform unification.
