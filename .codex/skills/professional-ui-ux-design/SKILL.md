---
name: professional-ui-ux-design
description: Design production-grade UI/UX for web applications with formal, implementation-ready artifacts. Use when deciding visual direction, navigation, page composition, interaction patterns, or component behavior, especially when the result must be documented through ADR + Mermaid flows + Penpot wireframes + design tokens + Lookbook specs.
---

# Professional UI/UX Design

Deliver high-quality interface decisions that are clear, testable, and easy to implement.

## Core Stack

Use this artifact stack as the default:
- ADR for design decisions and trade-offs
- Mermaid for information architecture and interaction flows
- Penpot for wireframes and visual exploration
- design tokens for color/spacing/typography contract
- Lookbook for Rails component states and behavior

## Repository Placement

Store design artifacts in `docs/design/` and keep links to decision records in `docs/adr/`.

Use this structure by default:
- `docs/design/README.md` as index of design decisions and assets
- `docs/design/flows/` for Mermaid navigation and interaction flows
- `docs/design/wireframes/` for Penpot board links and exported snapshots
- `docs/design/tokens/` for semantic token specs
- `docs/design/components/` for Lookbook-oriented component behavior notes

## Workflow

1. Frame the design problem in one sentence.
2. Capture goals, constraints, and success criteria.
3. Separate facts, assumptions, and unknowns.
4. Generate at least 3 concrete options (include one conservative and one bold).
5. Evaluate options by usability, implementation complexity, delivery speed, maintainability, accessibility, and mobile behavior.
6. Recommend one option and define guardrails, risks, and fallback path.
7. Produce formal artifacts and handoff notes in `docs/design/`.
8. Sync decision links between `docs/design/` and `docs/adr/`.

## Mandatory Artifacts

For each meaningful design decision, produce or update these artifacts:
1. ADR entry with selected option and rejected alternatives (`docs/adr/`).
2. Mermaid flow(s) for navigation and key user journeys (`docs/design/flows/`).
3. Penpot board plan with links/exports (`docs/design/wireframes/`).
4. Design token spec with semantic names and usage rules (`docs/design/tokens/`).
5. Lookbook component spec for states, variants, and edge cases (`docs/design/components/`).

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
6. Artifact checklist with file paths created/updated
7. Assumptions and open questions
