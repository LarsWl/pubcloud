# Project Guide

This repository contains a personal self-hosted cloud project for the owner and close family.
Use this file as the quick-start guide for future work.
Use `docs/adr/` as the source of truth for major architectural decisions.
If this file and an ADR diverge, update the ADR and then align this file.

## Product Goal

Build a personal cloud that:

- stores private files and shared family files
- supports authenticated upload, download, and access control
- streams movies and music on Android TV, Android, and iPhone
- is reachable through the internet under the owner's domain
- runs primarily on a personal MacBook M1 with external storage

## Current Baseline

- The custom cloud application is a `Ruby on Rails` app.
- Frontend stack is `ERB + Hotwire + Stimulus`.
- The Rails app must run as a Dockerized application.
- Media streaming is delegated to `Jellyfin`.
- Jellyfin runs natively on `macOS` while the host is the MacBook M1.
- Shared storage starts on a single external `2 TB` drive.
- Phase one is backup-first; RAID is a future evolution, not a starting requirement.
- Reverse proxy configuration lives in this repository and is intended to be deployed separately on a public server via `docker compose`.

## Accepted Architecture Decisions

The current baseline is defined by these ADRs:

- `docs/adr/2026-03-12-001-hybrid-rails-and-jellyfin-architecture.md`
- `docs/adr/2026-03-12-002-mixed-deployment-docker-for-rails-native-jellyfin.md`
- `docs/adr/2026-03-12-003-secure-public-exposure-via-reverse-proxy.md`
- `docs/adr/2026-03-12-004-backup-first-single-disk-storage-baseline.md`
- `docs/adr/2026-03-12-005-rails-active-storage-and-acl-metadata.md`
- `docs/adr/2026-03-12-006-windows-network-drive-via-webdav-compatibility.md`
- `docs/adr/2026-03-13-001-server-side-torrent-ingestion-to-shared-storage.md`
- `docs/adr/2026-03-13-002-origin-connectivity-via-tailscale-between-vps-and-mac.md`
- `docs/adr/2026-03-13-003-mvp-access-model-and-invite-only-onboarding.md`

In practice this means:

- Rails owns authentication, file browsing, uploads, downloads, sharing rules, and application UX.
- `Active Storage` with local disk storage is the initial file-attachment layer.
- Authorization and sharing rules live in the application and database, not in ad hoc filesystem permissions.
- Jellyfin owns media indexing and playback.
- Transcoding is available as a fallback, but the media library should be optimized for `Direct Play` when practical.
- Public exposure happens through HTTPS reverse proxy entry points such as `cloud.<domain>` and `media.<domain>`.
- Origin connectivity between public VPS and home Mac uses `Tailscale`.
- `WebDAV` is a compatibility path for Windows network-drive access, not the main ingestion workflow.
- Torrent-based media ingestion should happen server-side near the shared disk, controlled remotely from Windows if needed.
- Account onboarding is `invite-only`, files are private by default, and sharing uses explicit grants or expiring signed links.

## Development Priorities

- Favor a working MVP over broad platform scope.
- Keep changes small, reversible, and easy to validate.
- Protect file privacy, authorization boundaries, and data integrity first.
- Avoid introducing extra infrastructure before there is a clear need.
- Prefer framework-native Rails solutions before custom subsystems.

## Testability Requirements

Every behavior change must be testable and should ship with automated coverage appropriate to its risk.

- Add or update tests for every behavior change.
- Bug fixes require a regression test.
- Cover domain logic with unit or service specs.
- Cover models with validation, association, and scope specs where relevant.
- Cover HTTP behavior with request specs.
- Cover critical user workflows with system specs when UI changes materially.
- Cover authorization boundaries explicitly, especially for uploads, downloads, sharing, and any future WebDAV endpoints.
- Cover storage and background-processing flows when files are moved, promoted, deleted, or exposed to Jellyfin.
- Do not merge security-sensitive or storage-sensitive behavior without meaningful automated coverage.
- If a temporary test gap is unavoidable, document it clearly in the change summary and close it in the next iteration.

## Code Standards

- Follow idiomatic `Ruby` and `Rails` conventions.
- Prefer small, cohesive classes and explicit service objects for workflows.
- Keep controllers thin and avoid callback-heavy models.
- Keep authorization explicit in the application layer.
- Use clear names, simple data flow, and predictable boundaries.
- Avoid premature abstraction and speculative generalization.
- Add comments only when the logic is genuinely non-obvious.
- Prefer configuration through environment variables and checked-in templates, never hard-coded secrets.
- Introduce linting and formatting rules early and keep the codebase compliant with them.
- Preserve compatibility with the architecture described in the ADRs unless a new ADR deliberately changes it.

## Iterative Development Process

Work iteratively instead of attempting large one-shot deliveries.

1. Restate the requirement and define the acceptance criteria.
2. Check whether the change is already covered by an existing ADR.
3. If the change affects architecture or major technical direction, create or update an ADR before or alongside implementation.
4. Implement the smallest useful slice that delivers value.
5. Add or update automated tests.
6. Verify behavior locally.
7. Update documentation affected by the change.

Iteration rules:

- Prefer thin vertical slices over large unfinished frameworks.
- Defer optional complexity until a real use case exists.
- Keep infrastructure and application changes understandable in isolation.
- When a change increases operational risk, write down guardrails and rollback notes.

## ADR Rules

- Store ADRs in `docs/adr/`.
- File naming must follow `YYYY-MM-DD-NNN-short-decision-name.md`.
- `NNN` is the zero-padded sequence for that date, starting at `001`.
- Continue numbering within the same date; do not renumber historical ADRs.
- Update `docs/adr/README.md` when ADRs are added or superseded.

## Non-Goals For Early Phases

- Building a custom media server instead of using Jellyfin
- Making WebDAV the primary large-file ingestion path
- Exposing `SMB` directly to the public internet
- Introducing RAID before backup and real usage justify it
- Adding major infrastructure only for theoretical scale
