# ADR: Use server-side torrent ingestion directly into shared storage

- Date: 2026-03-13
- Status: decided
- Group: integration

## Issue
The project needs a practical ingestion workflow for large media files from a Windows machine without forcing a double-transfer pattern where files are first downloaded to the Windows computer and then uploaded again into the cloud. The solution should work well with a home-hosted MacBook M1, preserve shared-storage organization, and avoid turning Windows network-drive compatibility into the main media-ingestion path.

## Decision
Use a self-hosted BitTorrent client running near the storage host as the primary ingestion path for media acquired from Windows, with completed downloads written directly into the shared storage area on the MacBook-attached external drive.

Phase-one direction:

- run a self-hosted torrent client on the MacBook host
- manage it remotely through its web interface over the existing reverse-proxy boundary or an admin-only access path
- write completed downloads directly into a staging or library directory on the external drive
- keep Windows network-drive access optional for manual file operations, but not as the main media-ingestion mechanism

## Assumptions
- The user mainly wants to initiate downloads from Windows, not perform heavy post-processing on Windows.
- The storage host can remain online long enough to complete downloads independently.
- Browser-based remote control is acceptable for adding `.torrent` files or magnet links.
- A small admin-only surface for torrent management is acceptable in this personal setup.

## Constraints
- The host is a MacBook M1 rather than a dedicated always-on server.
- Large torrent workloads are a poor fit for WebDAV or internet-exposed SMB shares.
- The media library and the Rails application share the same underlying host storage constraints.

## Positions
Viable alternatives considered.

### Position 1: Download on Windows and upload to the cloud
Use the Windows machine as the downloader, then transfer the finished files into the cloud through the browser UI or a mounted drive.

### Position 2: Mount the cloud as a Windows drive and save torrents there
Use WebDAV or SMB-like semantics so the Windows torrent client writes directly to the remote cloud path.

### Position 3: Run the torrent client on the storage host and control it remotely
Place the BitTorrent client next to the disk and let Windows act only as the control point.

## Argument
Position 3 is the best fit for the real workflow. It removes the redundant upload step, avoids unreliable torrent writes over WebDAV or WAN-mounted drives, and keeps large-file I/O local to the disk that will actually store the media. Position 1 is simple but wastes time, bandwidth, and local disk space on the Windows machine. Position 2 looks attractive ergonomically, but torrent clients perform frequent random writes and partial-file updates that are a poor match for WebDAV and risky over remote network-drive semantics. Running the client next to storage is the most operationally sound design.

## Implications
- The project gains a separate ingestion surface for media acquisition workflows.
- Torrent downloads should land in a staging directory first so incomplete or unreviewed files do not pollute the final Jellyfin library structure.
- Admin access to the torrent web UI should be more restricted than regular user-facing cloud access.
- A later ADR may choose the exact client implementation and automation around post-download classification or media moves.

## Related Decisions
- [2026-03-12-001-hybrid-rails-and-jellyfin-architecture.md](./2026-03-12-001-hybrid-rails-and-jellyfin-architecture.md)
- [2026-03-12-002-mixed-deployment-docker-for-rails-native-jellyfin.md](./2026-03-12-002-mixed-deployment-docker-for-rails-native-jellyfin.md)
- [2026-03-12-003-secure-public-exposure-via-reverse-proxy.md](./2026-03-12-003-secure-public-exposure-via-reverse-proxy.md)
- [2026-03-12-004-backup-first-single-disk-storage-baseline.md](./2026-03-12-004-backup-first-single-disk-storage-baseline.md)
- [2026-03-12-005-rails-active-storage-and-acl-metadata.md](./2026-03-12-005-rails-active-storage-and-acl-metadata.md)
- [2026-03-12-006-windows-network-drive-via-webdav-compatibility.md](./2026-03-12-006-windows-network-drive-via-webdav-compatibility.md)

## Related Requirements
- Initiate media ingestion conveniently from Windows
- Avoid double transfer through local download plus separate upload
- Keep the project self-hosted and open-source
- Preserve secure internet-facing boundaries

## Related Artifacts
- Future torrent-client installation and configuration
- Future `infra/reverse-proxy/` admin route configuration
- Shared storage staging directory layout
- Future runbook for adding downloads and promoting completed media

## Related Principles
- Move data as few times as possible
- Place heavy I/O workloads next to storage
- Keep compatibility interfaces secondary to purpose-built ingestion flows

## Notes
- Transmission is a strong phase-one candidate on macOS because its official site describes it as a native Apple Silicon application with a built-in web interface and a low resource footprint.
- qBittorrent remains a viable alternative because it offers a rich remote Web UI, but its official downloads page notes that the macOS build is only lightly supported.
