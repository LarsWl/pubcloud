# ADR: Use mixed deployment with Docker for Rails and native Jellyfin on macOS

- Date: 2026-03-12
- Status: decided
- Group: integration

## Issue
The user explicitly wants the custom web application to run as a Docker image. At the same time, the host platform is a MacBook M1, and the media server needs to support reliable playback and hardware-aware transcoding where necessary.

## Decision
Deploy the custom Rails stack in Docker containers, but run Jellyfin natively on macOS instead of inside Docker while the host remains the MacBook M1.

The target runtime split is:

- Docker Compose for Rails app, PostgreSQL, Redis, background jobs, and related internal services
- host bind mounts from the external drive into the Rails containers where needed
- native Jellyfin installation on macOS managed separately from the Docker stack

## Assumptions
- A mixed runtime model is acceptable in exchange for better media-server behavior.
- Docker Desktop is available on the MacBook and can expose the required host paths to containers.
- Jellyfin will benefit from native macOS execution more than from deployment uniformity.

## Constraints
- Official Jellyfin documentation does not support Docker on macOS hosts and documents broken features on non-Linux Docker hosts.
- Docker Desktop on macOS runs the Docker daemon inside a Linux VM, which makes host path sharing an explicit deployment concern.
- Apple VideoToolbox acceleration is available only on macOS for Apple hardware in the documented Jellyfin path.

## Positions
Viable alternatives considered.

### Position 1: Containerize everything, including Jellyfin
Run the entire system inside Docker for operational uniformity.

### Position 2: Mixed deployment with Dockerized Rails and native Jellyfin
Keep the application stack in containers, but install Jellyfin directly on the Mac host.

### Position 3: Run everything natively on the MacBook
Avoid Docker entirely and use native package management and services for all components.

## Argument
Position 2 best satisfies the actual constraints. It keeps the custom Rails application aligned with the requirement to ship as a Docker image while avoiding the documented limitations of running Jellyfin in Docker on macOS. Position 1 looks cleaner on paper but would accept broken or unsupported media-server behavior on the actual host. Position 3 would simplify filesystem sharing but would violate the explicit containerization goal for the application. For this project stage, mixed deployment is the most pragmatic and lowest-risk choice.

## Implications
- Operations will involve both Docker-managed services and one native macOS service.
- Startup, logs, upgrades, and health checks need a small runbook because not everything lives in the same control plane.
- Shared storage paths must be visible both to Docker containers and to the native Jellyfin process.
- If the project later migrates to a Linux mini-server, containerizing Jellyfin can be reconsidered.

## Related Decisions
- [2026-03-12-001-hybrid-rails-and-jellyfin-architecture.md](./2026-03-12-001-hybrid-rails-and-jellyfin-architecture.md)
- [2026-03-12-004-backup-first-single-disk-storage-baseline.md](./2026-03-12-004-backup-first-single-disk-storage-baseline.md)
- [2026-03-12-005-rails-active-storage-and-acl-metadata.md](./2026-03-12-005-rails-active-storage-and-acl-metadata.md)
- [2026-03-12-003-secure-public-exposure-via-reverse-proxy.md](./2026-03-12-003-secure-public-exposure-via-reverse-proxy.md)

## Related Requirements
- Run the custom web application through a Docker image
- Host the system on a personal MacBook M1
- Support media streaming to family devices with open-source tooling

## Related Artifacts
- Future `Dockerfile`
- Future `compose.yaml`
- Native Jellyfin installation and service management notes
- Reverse proxy upstream configuration

## Related Principles
- Honor explicit product constraints where practical
- Prefer supported runtime models over cosmetically uniform ones
- Keep phase-one operations simple and reversible

## Notes
- Official Jellyfin docs recommend native installation on macOS instead of Docker on macOS hosts and document broken features otherwise.
- Official Jellyfin docs also document Apple VideoToolbox-based hardware acceleration on macOS 12+ and Apple Silicon support in recent server versions.
- Running Jellyfin natively on macOS does not limit the system to Direct Play. It preserves the option to use hardware-assisted transcoding on Apple hardware when a client cannot play the source media directly.
