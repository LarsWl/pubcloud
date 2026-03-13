# ADR: Adopt HTML-first interface strategy for MVP and defer full REST API implementation

- Date: 2026-03-14
- Status: decided
- Group: integration

## Issue
The team initially chose a REST-first MVP contract, but current near-term delivery scope is a single first-party Rails web app using ERB + Hotwire + Stimulus, with no confirmed mobile app or external integration client yet. We need to minimize delivery overhead while keeping future API options open.

## Decision
Adopt an HTML-first interface strategy for MVP delivery and defer implementation of a full versioned REST API until a concrete external client need appears.

Phase-one direction:

- deliver core UX through Rails HTML/Turbo endpoints first
- prefer Turbo Frames/Streams updates for interactive flows before introducing custom JSON endpoints
- allow narrow internal JSON responses only when a Stimulus use case cannot be solved cleanly with Turbo
- keep authorization, ACL, and business workflows in policies/services so interfaces remain replaceable
- defer public `api/v1` rollout, resource versioning, and external API compatibility commitments

## Assumptions
- Primary MVP users are owner and invited family members through the web app.
- Team capacity is constrained and should prioritize secure file workflows over interface duplication.
- A future API can be added with lower risk if domain logic stays interface-agnostic.

## Constraints
- Private-by-default access and explicit ACL boundaries must be preserved.
- Invite-only onboarding and admin boundaries remain mandatory.
- Architecture must remain reversible and compatible with future REST introduction.

## Positions
Viable alternatives considered.

### Position 1: HTML-first MVP with selective internal JSON fallback
Build core features with server-rendered Rails + Hotwire, and add JSON only for narrow Stimulus needs.

### Position 2: Continue REST-first plus parallel Hotwire UI
Build full REST resources now while also maintaining HTML/Turbo flows.

### Position 3: Pure HTML-only with no JSON responses
Use only HTML/Turbo responses and forbid any JSON endpoints in MVP.

## Argument
Position 1 best matches current product phase. It keeps implementation speed high and avoids maintaining two full interface contracts too early. Compared with Position 2, it reduces controller duplication, contract maintenance, and test matrix size. Compared with Position 3, it keeps pragmatic flexibility for targeted Stimulus interactions that may need JSON payloads.

## Implications
- MVP delivery focuses on feature-complete HTML workflows first.
- Public API documentation and versioned REST contracts are postponed.
- Request/system tests should prioritize end-user flows in the server-rendered app.
- Domain services and policies become the stable core reused by both current HTML and future API interfaces.

## Related Decisions
- [2026-03-12-005-rails-active-storage-and-acl-metadata.md](./2026-03-12-005-rails-active-storage-and-acl-metadata.md)
- [2026-03-13-003-mvp-access-model-and-invite-only-onboarding.md](./2026-03-13-003-mvp-access-model-and-invite-only-onboarding.md)
- [2026-03-13-004-rest-first-api-contract-and-defer-s3-compatibility.md](./2026-03-13-004-rest-first-api-contract-and-defer-s3-compatibility.md) (superseded by this ADR for MVP sequencing)

## Related Requirements
- secure authenticated file access and sharing for web users
- fast MVP delivery with reversible architecture
- low operational complexity in early phase

## Related Artifacts
- Rails web controllers in `app/controllers/*`
- Hotwire views in `app/views/*`
- Stimulus controllers in `app/javascript/controllers/*`
- policies and services in `app/policies/*` and `app/services/*`

## Related Principles
- favor working MVP over speculative scope
- keep security-sensitive behavior explicit and testable
- evolve architecture incrementally from real usage

## Notes
- This ADR supersedes the MVP sequencing part of `2026-03-13-004`.
- REST API support remains a possible future direction, triggered by a concrete client requirement.
