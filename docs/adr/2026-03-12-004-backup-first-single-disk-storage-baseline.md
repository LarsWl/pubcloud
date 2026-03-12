# ADR: Start with a backup-first single-disk storage baseline

- Date: 2026-03-12
- Status: decided
- Group: data

## Issue
The project needs a storage baseline that works immediately with the currently available hardware: one external 2 TB Toshiba drive attached to the MacBook M1. The user wants room to evolve toward RAID later, but phase one needs low complexity, predictable operations, and a path to better reliability without blocking implementation.

## Decision
Use the existing external 2 TB drive as the primary storage device in phase one, with a backup-first policy instead of introducing RAID immediately.

The storage plan is:

- keep one primary shared storage root on the external drive
- separate directories for application-managed files and Jellyfin media libraries
- require a stable mount path and host-level monitoring for disk availability
- treat RAID as a future scaling/reliability project only after real usage validates the product

## Assumptions
- Early usage volume fits within 2 TB for the initial phase.
- A small amount of downtime or manual intervention is acceptable in a personal project.
- The user can add backup capacity before storing irreplaceable content at scale.
- RAID is desired primarily for future reliability and storage evolution, not for day-one performance.

## Constraints
- Only one external disk is currently available.
- The host is a laptop, which makes always-on storage less stable than a dedicated server.
- Any solution must be simple enough to maintain personally.

## Positions
Viable alternatives considered.

### Position 1: Single external disk with backup-first discipline
Use the current drive now, keep the topology simple, and add backup and health checks before adding redundancy.

### Position 2: Introduce RAID immediately
Buy additional disks and a RAID-capable enclosure before building the first usable version.

### Position 3: Introduce an object-storage layer immediately
Add a service such as MinIO or another storage abstraction from day one, even though the physical data still lives on the same host and disk.

## Argument
Position 1 is the right starting point because it minimizes cost, operational burden, and setup time while still giving a clean migration path later. Position 2 adds hardware cost, enclosure selection, disk management, and recovery complexity before the product has proven value. Position 3 introduces software indirection without solving the underlying single-disk risk. For a personal project, the most important early reliability principle is to separate backups from redundancy and keep the initial topology understandable.

## Implications
- The system remains vulnerable to primary-disk failure until a backup strategy is implemented.
- Capacity and throughput are bounded by a single USB-attached disk.
- A clear storage root and directory convention become important because future migration may move data to RAID or another host.
- A later storage-evolution ADR will be needed when adding backup automation, RAID, or host migration.

## Related Decisions
- [2026-03-12-001-hybrid-rails-and-jellyfin-architecture.md](./2026-03-12-001-hybrid-rails-and-jellyfin-architecture.md)
- [2026-03-12-005-rails-active-storage-and-acl-metadata.md](./2026-03-12-005-rails-active-storage-and-acl-metadata.md)
- [2026-03-12-002-mixed-deployment-docker-for-rails-native-jellyfin.md](./2026-03-12-002-mixed-deployment-docker-for-rails-native-jellyfin.md)
- [2026-03-12-006-windows-network-drive-via-webdav-compatibility.md](./2026-03-12-006-windows-network-drive-via-webdav-compatibility.md)

## Related Requirements
- Store uploaded files, movies, and music on local hardware
- Provide a practical starting point using currently owned equipment
- Preserve a path toward better reliability later

## Related Artifacts
- External drive partitioning and filesystem choice
- Future storage mount configuration on the MacBook
- Backup scripts or runbooks
- Media library folder layout

## Related Principles
- Prefer the simplest topology that can work now
- Distinguish backup concerns from redundancy concerns
- Defer capital and operational cost until usage justifies them

## Notes
- This ADR does not choose the final backup product yet; it only establishes that backup takes priority over RAID in the first phase.
- If the disk is currently formatted with a filesystem that does not preserve reliable permissions, reformatting should be evaluated before implementation starts.
