# ADR: Define MVP file browser visual direction and navigation architecture

- Date: 2026-03-14
- Status: decided
- Group: presentation

## Issue
The project needs a concrete and implementation-ready UI direction for the MVP file browser. The team already leans toward a simple light palette, grid-oriented file browsing, and a folder tree, but the placement of global page navigation is unresolved. Without a decision, implementation in ERB/Hotwire risks inconsistent layout patterns and rework.

## Decision
Use a balanced layout that separates global navigation from folder navigation while keeping the interface simple.

Accepted option from alternatives: **Position 2** (top app bar for global pages + left sidebar for folder tree).

MVP direction:

- use a light palette with white base surfaces and soft blue accent tokens
- keep contrast and readable text as first priority; accent color is decorative, not structural
- render files in a card/grid view by default in the main content area
- keep a persistent left sidebar on desktop for folder tree and context filters
- place global page navigation in a top app bar (for example: Dashboard, Files, Shared, Admin)
- use breadcrumbs above content for current folder path and fast upward navigation
- mirror global navigation on mobile with a bottom tab bar while keeping folder tree as a slide-over panel

## Assumptions
- Primary users are owner and invited family members with mixed technical skill levels.
- Most sessions happen on desktop/laptop, with occasional mobile access.
- MVP scope should minimize visual complexity and implementation overhead.

## Constraints
- HTML-first Rails UI with Hotwire should remain the delivery default.
- Layout must be responsive and usable on small mobile screens.
- Navigation structure must not obscure authorization boundaries between user/admin areas.

## Positions
Viable alternatives considered.

### Position 1: Single left rail for both global pages and folder tree
Put global navigation links at the top of the left sidebar and folder tree below them.

### Position 2: Top app bar for global pages plus left sidebar for folder tree
Separate global section switching from in-filesystem navigation and keep the main area focused on file grid content.

### Position 3: Command-palette-first navigation with minimal persistent chrome
Use keyboard/search-driven navigation as primary and reduce persistent sidebar/header elements.

## Argument
Position 2 is the best fit now. Compared with Position 1, it avoids overloading one sidebar and keeps the folder tree mentally scoped to filesystem context only. Compared with Position 3, it is easier for non-technical family users and faster to implement in server-rendered Rails views. It also gives clean responsive behavior: desktop keeps top bar + sidebar; mobile maps naturally to top header + bottom tabs + optional folder drawer.

## Implications
- Layout templates should standardize regions: top app bar, left sidebar, content header (breadcrumbs/actions), main grid.
- Navigation labels and routes should keep admin and user-facing sections clearly separated.
- Frontend implementation should introduce shared partials/components for app bar, sidebar tree, and breadcrumbs to avoid divergence.
- Follow-up UX tuning should validate spacing, contrast, and hit targets with real family-user feedback.

## Related Decisions
- [2026-03-14-001-html-first-interface-and-defer-rest-api-implementation.md](./2026-03-14-001-html-first-interface-and-defer-rest-api-implementation.md)
- [2026-03-14-002-html-first-stimulus-structure-and-ui-endpoints-template.md](./2026-03-14-002-html-first-stimulus-structure-and-ui-endpoints-template.md)
- [2026-03-13-003-mvp-access-model-and-invite-only-onboarding.md](./2026-03-13-003-mvp-access-model-and-invite-only-onboarding.md)

## Related Requirements
- simple and understandable private cloud UI for owner and family
- secure access with clear section boundaries and predictable navigation
- responsive behavior across desktop and mobile

## Related Artifacts
- `app/views/layouts/application.html.erb`
- `app/views/dashboard/show.html.erb`
- future file-browser views and shared navigation partials in `app/views/**/*`
- route structure in `config/routes.rb`

## Related Principles
- prioritize usability and predictability over visual novelty
- keep implementation small, reversible, and maintainable
- preserve explicit boundaries for security-sensitive flows

## Notes
- Option 2 is accepted as the current design baseline for MVP implementation.
