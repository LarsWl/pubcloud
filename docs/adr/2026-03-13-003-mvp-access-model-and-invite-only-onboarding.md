# ADR: Define MVP access model with invite-only onboarding, signed links, and retention rules

- Date: 2026-03-13
- Status: decided
- Group: application

## Issue
The project is moving from architecture planning to first implementation of the Rails application. Before coding starts, the MVP must define clear and testable rules for onboarding, access control, temporary sharing links, and file lifecycle behavior to avoid rework in models, policies, and controllers.

## Decision
Adopt a balanced MVP access model with explicit roles and private-by-default storage behavior.

Phase-one decisions:

- use `invite-only` onboarding; open self-registration is disabled
- use `Devise` for authentication in Rails
- keep Rails and Ruby on current stable releases at bootstrap time
- keep all uploaded content private by default
- support temporary signed links for both files and folders with default TTL `24 hours`
- use two global account roles: `admin` and `user`
- use resource access semantics where owners can explicitly share with members; admin rights do not grant file-content visibility
- allow admins to access administration capabilities (invite management and audit/system logs) without inheriting access to private user files
- use `soft delete` with a `30-day` recovery window before permanent deletion
- enforce upload size limit at `200 GB` per file
- do not enforce extension allowlists in MVP
- keep a single file entity for stored content and split media-specific data into dedicated metadata fields/entities to preserve clean boundaries with Jellyfin workflows
- for MVP test strategy, prioritize `RSpec` model/request/system coverage and defer `rspec-swagger` until a stable public JSON API exists
- for minimal early-stage protection, run daily `pg_dump` backups to internal Mac storage with short retention; acknowledge this is not disk-failure protection while only one external data disk exists

## Assumptions
- The project is used by a small trusted family group, so invite-only onboarding is practical.
- Signed-link access is read-only in MVP.
- Folder links expose folder browsing and download-only behavior for files within the shared folder scope.
- The owner can provision at least modest free space on internal storage for retained PostgreSQL dumps.

## Constraints
- The primary shared data path currently depends on one external disk.
- The MVP must stay small and reversible while preserving privacy guarantees.
- The Rails stack remains `ERB + Hotwire + Stimulus` with Dockerized app runtime.

## Positions
Viable alternatives considered.

### Position 1: Balanced MVP with explicit private defaults and scoped admin powers
Implement invite-only onboarding, strict private defaults, signed links with expiry, and admin operations that exclude file-content access.

### Position 2: Simpler MVP with broad admin visibility and no soft-delete retention
Treat admin as superuser for all content, skip recovery window, and reduce policy complexity.

### Position 3: Heavier MVP with broad ACL matrix and API-first governance
Add complex policy roles, granular share actions, and API documentation stack up front.

## Argument
Position 1 is the best fit now because it enforces privacy boundaries early without introducing enterprise-level policy complexity. Compared with Position 2, it avoids a major trust and security regression where admins can read private user content. Compared with Position 3, it delivers the needed behavior quickly and keeps implementation scope aligned with a home project. The selected model also maps cleanly to future expansion: more share actions, richer policy rules, and API documentation can be added later without breaking core assumptions.

## Implications
- Authorization policies must explicitly separate administrative capabilities from content visibility.
- Signed-link generation and validation become a core security boundary and require dedicated tests.
- Soft-delete retention requires background cleanup and recovery flows.
- Folder-link behavior requires careful scope checks to prevent path traversal or accidental overexposure.
- Large upload handling (`200 GB`) requires streaming-friendly handling and timeout-aware deployment settings.
- The early backup approach protects against some operational mistakes but not external-disk hardware failure.

## Related Decisions
- [2026-03-12-001-hybrid-rails-and-jellyfin-architecture.md](./2026-03-12-001-hybrid-rails-and-jellyfin-architecture.md)
- [2026-03-12-002-mixed-deployment-docker-for-rails-native-jellyfin.md](./2026-03-12-002-mixed-deployment-docker-for-rails-native-jellyfin.md)
- [2026-03-12-004-backup-first-single-disk-storage-baseline.md](./2026-03-12-004-backup-first-single-disk-storage-baseline.md)
- [2026-03-12-005-rails-active-storage-and-acl-metadata.md](./2026-03-12-005-rails-active-storage-and-acl-metadata.md)
- [2026-03-12-006-windows-network-drive-via-webdav-compatibility.md](./2026-03-12-006-windows-network-drive-via-webdav-compatibility.md)

## Related Requirements
- Dockerized Rails application with PostgreSQL
- Invite-based onboarding for trusted users
- Private files with controlled temporary sharing
- Separation of admin operations and private data visibility
- Recoverability window for accidental deletions

## Related Artifacts
- Future Rails models: users, invites, files/folders, shares, temporary links, audit events
- Policy layer and request/system specs for authorization boundaries
- Background jobs for soft-delete lifecycle and cleanup
- Operational scripts or tasks for daily PostgreSQL dumps

## Related Principles
- Private-by-default access
- Explicit authorization over implicit trust
- MVP scope discipline with reversible implementation steps
- Security-sensitive behavior must be covered by automated tests

## Notes
- This ADR defines the MVP behavior baseline and should be treated as implementation guidance for the first Rails milestone.
- Backup strategy should be revisited once a second independent storage target becomes available.
