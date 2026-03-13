# ADR: Adopt REST-first API contract and defer S3-compatible API

- Date: 2026-03-13
- Status: superseded
- Group: integration

Superseded by: [2026-03-14-001-html-first-interface-and-defer-rest-api-implementation.md](./2026-03-14-001-html-first-interface-and-defer-rest-api-implementation.md)

## Issue
The project is preparing implementation of file and access-control controllers. We need to choose an API contract strategy now to avoid designing endpoints twice or introducing protocol complexity that slows MVP delivery.

## Decision
Use a REST-first API contract for the cloud application in MVP, and explicitly defer S3-compatible API support to a later phase.

Phase-one direction:

- implement application APIs with conventional Rails REST resources for files, folders, grants, and sharing workflows
- keep authorization and ACL checks in the Rails policy/domain layer
- do not implement S3 protocol semantics (SigV4 signing, bucket/object API parity, multipart semantics) in MVP
- keep internal domain services protocol-agnostic so a later adapter can expose selected S3-compatible endpoints if a concrete need appears

## Assumptions
- Primary clients in phase one are first-party web UI and tightly scoped internal consumers.
- Team capacity is limited and should prioritize secure feature completion over broad protocol compatibility.
- Existing ADR direction favors small, reversible MVP slices.

## Constraints
- The app must preserve private-by-default behavior and explicit authorization boundaries.
- The current project scope already includes invite onboarding, ACL modeling, soft delete behavior, and signed links.
- Introducing S3 compatibility early would add significant implementation and testing surface.

## Positions
Viable alternatives considered.

### Position 1: REST-first API for MVP and defer S3 compatibility
Deliver file workflows using standard REST endpoints and postpone S3 adapter work.

### Position 2: Implement partial S3-compatible API immediately
Add a subset of S3 behavior now (object upload/download/list) while still maintaining REST endpoints.

### Position 3: S3-first contract as primary API
Make S3-compatible behavior the main application interface from the beginning.

## Argument
Position 1 best matches MVP goals and current constraints. It maximizes delivery speed, keeps authorization logic straightforward to validate, and avoids early lock-in to protocol details unrelated to immediate user value. Compared with Position 2, it prevents split attention between two API contracts during foundational work. Compared with Position 3, it avoids high complexity around request signing, multipart edge cases, and compatibility testing that is not required for the current product phase.

## Implications
- Controller design will follow clear REST resource boundaries.
- Domain logic should remain reusable so additional API adapters can be introduced later.
- S3 compatibility remains a deliberate future decision triggered by concrete client requirements.
- Documentation and tests should focus on REST behavior and ACL correctness in the near term.

## Related Decisions
- [2026-03-12-005-rails-active-storage-and-acl-metadata.md](./2026-03-12-005-rails-active-storage-and-acl-metadata.md)
- [2026-03-12-006-windows-network-drive-via-webdav-compatibility.md](./2026-03-12-006-windows-network-drive-via-webdav-compatibility.md)
- [2026-03-13-003-mvp-access-model-and-invite-only-onboarding.md](./2026-03-13-003-mvp-access-model-and-invite-only-onboarding.md)

## Related Requirements
- secure authenticated upload/download and ACL-managed sharing
- rapid MVP delivery with reversible architecture
- compatibility path decisions should be driven by concrete usage

## Related Artifacts
- future REST controllers in `app/controllers/api/v1/*`
- policy and authorization tests for file/grant endpoints
- API documentation for first-party clients

## Related Principles
- favor working MVP over speculative scope
- keep security-sensitive behavior explicit and testable
- prefer incremental architecture evolution

## Notes
- Deferring S3 compatibility is not a rejection of it; it is a sequencing decision.
- If a concrete external client requires S3 semantics, a follow-up ADR should define supported scope and constraints.
