# ADR: Support Windows network drive compatibility through WebDAV over HTTPS

- Date: 2026-03-12
- Status: decided
- Group: integration

## Issue
The project now includes a requirement to let Windows users add the personal cloud as a network drive. The solution should work over the internet, stay compatible with the application's authorization model, and avoid exposing unsafe file-sharing protocols directly from a home-hosted MacBook.

## Decision
Support Windows network-drive compatibility through a WebDAV interface exposed over HTTPS as a secondary access mode for the custom cloud application, not as the preferred ingestion path for large media uploads.

Phase-one direction:

- browser access remains the primary user experience
- Windows drive mapping is provided through WebDAV over HTTPS, not direct SMB exposure over the internet
- the WebDAV interface must reuse Rails authentication and application-level ACLs
- WebDAV is intended for compatibility-oriented file access and light document workflows, not torrent-driven media ingestion
- local-network SMB sharing may be added later for LAN-only scenarios, but it is not the public access contract

## Assumptions
- The requirement targets Windows compatibility first, not perfect native integration on every desktop platform.
- Network-drive support is mainly for convenience with document-style access rather than high-performance media workflows.
- The reverse proxy can forward WebDAV-compatible HTTP methods and headers correctly.

## Constraints
- Exposing SMB directly to the internet is a poor security fit for this project.
- Windows WebDAV support exists but has client quirks and lower performance than native SMB.
- The same storage objects must remain governed by the Rails application's authorization rules.

## Positions
Viable alternatives considered.

### Position 1: Expose SMB shares directly
Provide a classic network share and let Windows map it as a drive through SMB.

### Position 2: Provide WebDAV over HTTPS
Expose a WebDAV-compatible interface behind the same internet-facing boundary as the cloud app.

### Position 3: Do not support network-drive mounting
Keep only the browser UI and optional sync/download workflows.

## Argument
Position 2 is the best compromise. It satisfies the Windows network-drive requirement using a protocol Windows can map over HTTPS, while keeping internet exposure inside the web boundary already required for the cloud app. Position 1 would be comfortable on a trusted LAN, but it is not an appropriate protocol to expose directly over the internet from a home-hosted laptop, and it would make application-level authorization harder to preserve. Position 3 would simplify implementation but would fail an explicit user requirement.

## Implications
- WebDAV should be treated as a compatibility interface, not the primary high-performance file protocol.
- The reverse proxy and application stack must support WebDAV verbs such as `PROPFIND`, `MKCOL`, `MOVE`, and `LOCK` where needed.
- Windows-specific documentation will be needed because WebDAV setup on Windows can be sensitive to client configuration and service state.
- Large-file editing semantics and filesystem-like expectations need explicit testing before the feature is considered reliable.
- Media-ingestion workflows should prefer server-side acquisition paths that write directly to shared storage.

## Related Decisions
- [2026-03-12-001-hybrid-rails-and-jellyfin-architecture.md](./2026-03-12-001-hybrid-rails-and-jellyfin-architecture.md)
- [2026-03-12-003-secure-public-exposure-via-reverse-proxy.md](./2026-03-12-003-secure-public-exposure-via-reverse-proxy.md)
- [2026-03-12-004-backup-first-single-disk-storage-baseline.md](./2026-03-12-004-backup-first-single-disk-storage-baseline.md)
- [2026-03-12-005-rails-active-storage-and-acl-metadata.md](./2026-03-12-005-rails-active-storage-and-acl-metadata.md)

## Related Requirements
- Windows network-drive compatibility
- Internet-facing access for trusted users
- Authorization and access separation across shared storage
- Self-hosted architecture on personal hardware

## Related Artifacts
- Future WebDAV endpoint or adapter implementation
- Reverse proxy configuration for WebDAV methods
- Windows setup guide for mapping the drive
- Access-control tests for WebDAV operations

## Related Principles
- Keep public access inside HTTPS-based interfaces
- Preserve one authorization model across all access methods
- Prefer compatibility layers over exposing unsafe infrastructure primitives

## Notes
- On a home LAN, SMB can still be a useful optional convenience later, but it should not replace the internet-facing WebDAV path.
- Microsoft documentation confirms that Windows can map WebDAV resources as network drives, but current Microsoft lifecycle guidance also marks the WebClient (WebDAV) service as deprecated and not started by default in Windows. That makes WebDAV acceptable as a compatibility feature, but weak as a core product workflow.
