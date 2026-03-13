---
name: project-documentation
description: Create and maintain project documentation artifacts for engineering teams. Use when the user asks to document architecture decisions in ADR format, capture implementation decisions for new or existing code, generate/update UML documentation (class, sequence, component, package, deployment), or formalize UI/UX design documentation in docs/design/.
---

# Project Documentation

Create documentation outputs:
1. ADR records for architectural/technical decisions.
2. UML diagrams for implemented code.
3. Design documentation artifacts in `docs/design/` for UI/UX decisions.

## Workflow

1. Inspect repository structure and detect architecture boundaries.
2. Identify decisions that are explicit or implicit in code/configuration.
3. Produce ADR artifacts using `references/adr-template-jeff-tyree.md`.
4. Produce UML artifacts using `references/uml-format.md`.
5. Produce or update design artifacts in `docs/design/` when interface decisions are involved.
6. Enforce SVG-first packaging for `docs/design/{flows,wireframes,tokens,components}`.
7. Return links to created/updated files and list assumptions.

## ADR Instructions

Use ADR for each substantial decision:
- architecture style and decomposition
- data storage or migration strategy
- API integration approach
- reliability, security, scalability, observability tradeoffs
- major framework/library adoption

Create one ADR file per decision in `docs/adr/`.
Use file naming: `YYYY-MM-DD-NNN-short-decision-name.md`.
`NNN` is the zero-padded sequence for that specific date, starting at `001`.
When adding ADRs on a date that already has decisions, continue that day's numbering instead of renumbering prior dates.
Keep status explicit: `pending`, `decided`, or `approved`.
Fill all sections from the template, including alternatives and implications.
Map every ADR to related requirements and impacted artifacts.

If the repository already has ADRs, preserve existing style and numbering, including the `YYYY-MM-DD-NNN` convention.

## UML Instructions

Generate UML from actual code behavior, not guessed architecture.
Default notation: PlantUML text files (`.puml`) in `docs/uml/`.
If the project already uses Mermaid, keep Mermaid format instead of PlantUML.

Choose diagram types by need:
- Class diagram: domain model and inheritance/composition.
- Sequence diagram: key runtime flows (request lifecycle, async jobs, integrations).
- Component diagram: modules/services and dependencies.
- Package diagram: bounded contexts and layer boundaries.
- Deployment diagram: runtime nodes, containers, external systems (if infra is present).

For each diagram:
- Add a short "Scope" line before the UML block.
- Keep only meaningful entities and relations.
- Use stable names from code (packages, classes, services, queues, topics, endpoints).
- Avoid decorative nodes and redundant arrows.

## Design Documentation Instructions

When the change includes UX/UI decisions, document them in `docs/design/` with explicit links to ADRs.

Use this structure by default:
- `docs/design/README.md` as index and decision map
- `docs/design/flows/` for navigation and user flows (Mermaid)
- `docs/design/wireframes/` for SVG wireframe packages and exported snapshots
- `docs/design/tokens/` for semantic design token specifications
- `docs/design/components/` for component behavior and Lookbook mapping notes

Enforce this packaging contract for each folder (`flows`, `wireframes`, `tokens`, `components`):
- include a root-level `*-latest.md` file
- include one or more root-level `*-latest-*.svg` files for the current accepted version
- for each decision, include markdown description + at least one SVG artifact
- do not leave decision records as markdown-only entries

Prefer incremental updates and keep artifact names descriptive and stable.

## Output Rules

Prefer incremental updates over full rewrites.
Add or update an index file when useful:
- `docs/adr/README.md` with ADR list and status.
- `docs/uml/README.md` with diagram list and intent.
- `docs/design/README.md` with design artifact list and linked ADRs.

Always report:
- what files were created/updated
- which decisions were captured
- SVG packaging compliance status across `docs/design/{flows,wireframes,tokens,components}`
- what assumptions or unresolved questions remain
