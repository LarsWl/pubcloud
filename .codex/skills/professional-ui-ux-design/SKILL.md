---
name: professional-ui-ux-design
description: Design production-grade UI/UX for web applications with formal, implementation-ready artifacts. Use when deciding visual direction, navigation, page composition, interaction patterns, or component behavior, especially when the result must be documented through ADR + Mermaid flows + SVG wireframes + design tokens + Lookbook specs.
---

# Professional UI/UX Design

Deliver high-quality interface decisions that are clear, testable, and easy to implement.

## Core Stack

Use this artifact stack as the default:
- ADR for design decisions and trade-offs
- Mermaid + SVG for information architecture and interaction flows
- SVG wireframes for visual exploration, with import-ready files in repo
- design tokens docs + SVG swatches for color/spacing/typography contract
- Lookbook component specs + SVG state boards for Rails component behavior

## Repository Placement

Store design artifacts in `docs/design/` and keep links to decision records in `docs/adr/`.

Use this structure by default:
- `docs/design/README.md` as index of design decisions and assets
- `docs/design/flows/` for Mermaid navigation and interaction flows
- `docs/design/wireframes/` for SVG wireframe packages and exported snapshots
- `docs/design/tokens/` for semantic token specs
- `docs/design/components/` for Lookbook-oriented component behavior notes

## SVG-First Packaging Standard (Mandatory)

For each folder in `docs/design/` (`flows`, `wireframes`, `tokens`, `components`) enforce:

1. Root-level latest package:
- one `*-latest.md` file that describes the current accepted version
- one or more `*-latest-*.svg` files with the visual artifact for that version

2. Decision packages:
- each decision is stored as a pair: decision description (`.md`) + decision visuals (`.svg`)
- no decision may be documented as markdown-only

3. Artifact completeness:
- `flows`: Mermaid source + exported SVG snapshots
- `wireframes`: screen descriptions + import-ready SVG screens
- `tokens`: token specs + SVG palette/scale boards
- `components`: behavior specs + SVG state/variant boards

4. Index discipline:
- each folder `README.md` must list latest package files and decision files
- `docs/design/README.md` must link to all latest package files

## Workflow

1. Frame the design problem in one sentence.
2. Capture goals, constraints, and success criteria.
3. Separate facts, assumptions, and unknowns.
4. Generate at least 3 concrete options (include one conservative and one bold).
5. Evaluate options by usability, implementation complexity, delivery speed, maintainability, accessibility, and mobile behavior.
6. Recommend one option and define guardrails, risks, and fallback path.
7. Produce formal artifacts and handoff notes in `docs/design/`.
8. Sync decision links between `docs/design/` and `docs/adr/`.
9. Validate SVG-first packaging before final handoff.

## Mandatory Artifacts

For each meaningful design decision, produce or update these artifacts:
1. ADR entry with selected option and rejected alternatives (`docs/adr/`).
2. Flow decision package in `docs/design/flows/`: `.md` description + `.svg` diagram artifacts.
3. Wireframe decision package in `docs/design/wireframes/`: `.md` description + import-ready `.svg` screens.
4. Token decision package in `docs/design/tokens/`: `.md` spec + `.svg` palette/scale artifacts.
5. Component decision package in `docs/design/components/`: `.md` behavior spec + `.svg` state artifacts.

Use templates in `references/design-artifacts.md`.

## Documentation Rule

After convergence, invoke skill `project-documentation` to record final design decisions in project docs.

Path: `/Users/egor/pubcloud/.codex/skills/project-documentation/SKILL.md`

When architecture/flow/component boundaries change materially:
- update `docs/adr/` and `docs/adr/README.md`
- add/update flow diagrams in `docs/uml/` (Mermaid or PlantUML by project convention)
- update `docs/design/` artifacts and `docs/design/README.md`
- update implementation notes if delivery behavior changed

## Quality Guardrails

- Prefer semantic token names (`--color-surface-primary`) over raw color names.
- Keep global navigation and in-page navigation conceptually separate.
- Keep desktop and mobile patterns consistent in information hierarchy.
- Enforce contrast and keyboard accessibility for interactive UI.
- Avoid decorative complexity that slows MVP delivery.
- Reuse existing design system patterns when present.

## Output Contract

Always return:
1. Problem framing
2. Options considered
3. Trade-off summary
4. Recommended decision
5. Risks and mitigations
6. Artifact checklist with file paths created/updated (`.md` and `.svg`)
7. SVG-first compliance check per folder (`flows`, `wireframes`, `tokens`, `components`)
8. Assumptions and open questions
