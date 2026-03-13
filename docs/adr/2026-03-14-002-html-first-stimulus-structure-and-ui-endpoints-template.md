# ADR: Standardize feature-oriented Stimulus structure and internal UI endpoint template for HTML-first MVP

- Date: 2026-03-14
- Status: decided
- Group: application

## Issue
With the HTML-first direction established, the project needs a repeatable implementation template for frontend interaction code and server endpoints. Without a shared structure, UI logic can fragment, duplicate responsibilities, and drift into accidental API-first design.

## Decision
Adopt a feature-oriented Stimulus organization and an HTML-first endpoint layout with selective internal JSON endpoints for interaction-only needs.

Template direction:

- organize Stimulus controllers by feature module, with a separate `shared` namespace for reusable UI behavior
- keep Stimulus focused on browser-side interaction orchestration (events, local UI state, network calls), not domain rules
- keep domain rules in Rails services and policies, reused by all interface paths
- implement primary feature actions as HTML/Turbo endpoints first
- add narrow JSON endpoints only for interaction cases that are not practical with Turbo-only flows (for example: autocomplete, lightweight lookups, async field assistance)
- treat JSON interaction endpoints as internal UI contracts, not public versioned API commitments

## Why This Is Used
This template supports the current product phase and team constraints:

- accelerates feature delivery by keeping one main interface mode (`HTML + Turbo`)
- preserves Rails-native productivity and reduces duplicated controller/resource layers
- keeps behavior consistent because all interfaces share the same authorization and service workflows
- allows incremental enhancement when a richer browser interaction is needed, without committing to full external API surface
- keeps future API introduction possible by preserving clear domain boundaries

## How This Is Used
Implementation rules for new features:

1. Create a feature module and place related Stimulus controllers under that module path.
2. Use Turbo Frames/Streams as the default mutation and refresh mechanism.
3. Add an internal JSON endpoint only when Turbo cannot cleanly support the required UX.
4. Route JSON endpoints next to the same feature resource (member/collection scope), with explicit `format: :json`.
5. Authorize all endpoints through the same policy layer and call the same service objects.
6. Keep error handling explicit:
   - HTML/Turbo path: render/stream with HTTP `422` for validation failures.
   - JSON path: return structured errors with HTTP `422`.

Reference route template (placeholder style):

```ruby
resources :<feature_resources> do
  member do
    post :<state_transition>
  end

  resources :<nested_feature_resources>, module: :<feature_resources>

  collection do
    get :<interaction_lookup>, defaults: { format: :json }
  end
end
```

Reference Stimulus template (placeholder style):

```text
app/javascript/controllers/
  shared/
    <shared_behavior>_controller.js
  <feature_module>/
    <interaction>_controller.js
    <secondary_interaction>_controller.js
```

## Assumptions
- MVP users are primarily first-party web users.
- The team prefers Rails-native patterns and low operational overhead.
- Not every browser interaction requires a public, versioned API contract.

## Constraints
- Authorization boundaries and private-by-default behavior must remain explicit.
- Interface choices must not bypass policy and service layers.
- The structure must remain easy to refactor into a future external API if needed.

## Positions
Viable alternatives considered.

### Position 1: Feature-oriented Stimulus + internal UI JSON fallback
Use HTML/Turbo as default and allow narrow JSON endpoints for specific interaction gaps.

### Position 2: Single global Stimulus namespace + ad hoc endpoints
Keep a flat JS controller layout and create endpoints opportunistically.

### Position 3: Full API-only interaction model
Drive browser interactions through a versioned API contract from the start.

## Argument
Position 1 gives the best balance for the current stage. It preserves speed and clarity while preventing uncontrolled endpoint sprawl. Compared with Position 2, it improves discoverability and maintainability through consistent feature boundaries. Compared with Position 3, it avoids unnecessary API overhead while retaining a path to future API expansion.

## Implications
- New feature work should begin with HTML/Turbo endpoint design and Stimulus feature modules.
- Internal interaction endpoints should remain small, explicit, and UI-scoped.
- Test strategy should prioritize request/system coverage of HTML flows and add request specs for JSON interaction endpoints where introduced.
- Code reviews should reject domain logic placed inside Stimulus controllers.

## Related Decisions
- [2026-03-14-001-html-first-interface-and-defer-rest-api-implementation.md](./2026-03-14-001-html-first-interface-and-defer-rest-api-implementation.md)
- [2026-03-13-003-mvp-access-model-and-invite-only-onboarding.md](./2026-03-13-003-mvp-access-model-and-invite-only-onboarding.md)
- [2026-03-12-005-rails-active-storage-and-acl-metadata.md](./2026-03-12-005-rails-active-storage-and-acl-metadata.md)

## Related Requirements
- ship usable MVP workflows quickly
- keep ACL/security behavior explicit and testable
- avoid unnecessary interface and maintenance complexity

## Related Artifacts
- `app/javascript/controllers/**/*`
- `app/controllers/**/*`
- `config/routes.rb`
- `app/services/**/*`
- `app/policies/**/*`

## Related Principles
- favor working MVP over speculative scope
- keep boundaries explicit and maintainable
- evolve toward API surface only from concrete client demand

## Notes
- This ADR defines an implementation template, not a one-time feature.
- If an external client requirement appears, a follow-up ADR should define public API scope and versioning policy.
