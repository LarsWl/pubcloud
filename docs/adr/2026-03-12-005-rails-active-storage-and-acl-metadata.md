# ADR: Use Rails Active Storage with application-level ACL metadata

- Date: 2026-03-12
- Status: decided
- Group: data

## Issue
The custom cloud application must support authenticated uploads, downloads, and sharing rules for close users on a shared disk. The solution should fit naturally into a Rails application, remain understandable for a personal project, and avoid inventing a storage abstraction too early.

## Decision
Use Rails Active Storage as the file-attachment layer for the custom cloud application, backed initially by local disk storage on the host-mounted external drive. Keep authorization and sharing rules in the application database rather than encoding access rules into directory names or operating-system users.

Phase-one shape:

- Rails manages blobs and file metadata through Active Storage
- PostgreSQL stores users, groups, ownership, and share grants
- the application issues authorized download links and enforces permissions before access
- media intended for Jellyfin is placed into managed library folders that Jellyfin can index, while Rails stores the metadata needed for upload and visibility workflows
- any future Windows network-drive interface must reuse the same application authorization model instead of bypassing it through raw filesystem access

## Assumptions
- Rails Active Storage provides enough baseline functionality for phase-one uploads and downloads.
- The application can tolerate local-disk semantics before any later move to S3-compatible storage.
- The user wants custom sharing behavior implemented in Rails rather than delegated to filesystem ACLs.

## Constraints
- The storage backend lives on a local host-attached disk rather than a managed cloud bucket.
- The app must run in Docker, so host paths need to be mounted carefully into containers.
- File access must remain private by default.

## Positions
Viable alternatives considered.

### Position 1: Rails Active Storage with local disk and database-backed ACLs
Use built-in Rails primitives for attachment management and keep sharing rules in relational models.

### Position 2: S3-compatible storage from day one
Introduce an object-storage service such as MinIO immediately and use the S3 adapter instead of the local disk service.

### Position 3: Custom file pipeline outside Active Storage
Store files directly on disk with custom controllers, metadata tables, and manual path management.

## Argument
Position 1 offers the best balance of speed, maintainability, and future flexibility. Active Storage is already part of Rails, supports a local Disk service for simple deployments, and still leaves room to migrate to S3-compatible storage later if the architecture outgrows direct disk access. Compared with Position 2, it avoids extra services, credentials, and moving parts in the first phase. Compared with Position 3, it avoids rebuilding attachment lifecycle behavior that Rails already handles well enough for a phase-one product.

## Implications
- The Rails application becomes the policy enforcement point for general file access.
- Signed or authorized delivery paths must be implemented carefully to avoid accidental public exposure.
- Storage migration remains possible later because the application contract is attachment-driven rather than path-driven.
- Media workflows need a clear rule for when uploaded files become part of Jellyfin libraries.

## Related Decisions
- [2026-03-12-001-hybrid-rails-and-jellyfin-architecture.md](./2026-03-12-001-hybrid-rails-and-jellyfin-architecture.md)
- [2026-03-12-004-backup-first-single-disk-storage-baseline.md](./2026-03-12-004-backup-first-single-disk-storage-baseline.md)
- [2026-03-12-002-mixed-deployment-docker-for-rails-native-jellyfin.md](./2026-03-12-002-mixed-deployment-docker-for-rails-native-jellyfin.md)
- [2026-03-12-003-secure-public-exposure-via-reverse-proxy.md](./2026-03-12-003-secure-public-exposure-via-reverse-proxy.md)
- [2026-03-12-006-windows-network-drive-via-webdav-compatibility.md](./2026-03-12-006-windows-network-drive-via-webdav-compatibility.md)

## Related Requirements
- Custom web application for uploads and downloads
- Authorization and sharing over a common disk
- Ruby on Rails implementation
- Internet-facing access with controlled permissions
- Windows network-drive compatibility without bypassing application ACLs

## Related Artifacts
- Future Rails models for users, memberships, files, and share grants
- Active Storage configuration
- Download controller or delivery proxy design
- Upload and file-browser UI flows

## Related Principles
- Prefer framework-native building blocks before custom infrastructure
- Keep access control in application policy rather than ad hoc filesystem tricks
- Choose a design that preserves future migration options

## Notes
- Rails guides confirm that Active Storage supports a local Disk service and S3-compatible backends, so this remains a reversible choice if the project later adopts object storage.
- This ADR does not yet choose the authorization gem or exact domain model.
