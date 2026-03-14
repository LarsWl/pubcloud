# Design Artifacts Template

Use this checklist to keep design output formal and implementation-ready.

## 1) ADR (decision record)

Minimum sections:
- Problem/Issue
- Decision
- Context and constraints
- Considered options
- Rationale
- Consequences and risks
- Related artifacts and links

## 2) Mermaid flows

At minimum:
- system or information architecture map
- one or more critical user journeys
- exception/edge flows when behavior differs
- exported SVG snapshots of accepted flow variants

For each flow artifact include:
- scope
- start and end states
- key transitions
- linked ADR/reference

## 3) SVG wireframe package

Prepare frames for:
- key pages/views for the current scope
- relevant form factors (for example desktop/mobile) when applicable
- operational states (for example loading/empty/error/forbidden) as applicable
- interaction-heavy states (selection, overlays, confirmations) when applicable

Output requirement:
- export import-ready SVG files and keep them in `docs/design/wireframes/`

## 4) Design tokens

Define at least:
- semantic color tokens
- typography tokens
- spacing and sizing tokens
- shape/elevation/motion tokens as needed
- SVG token boards (palette, scales, and references)

Use semantic naming and mapping notes:
- token name
- value
- intent/usage
- component examples

## 5) Lookbook component spec

For each key component document:
- purpose
- variants
- states (default/hover/focus/disabled/error)
- accessibility notes
- data/content constraints
- include SVG state boards for key variants and transitions

## 6) Packaging rule (mandatory)

For each folder in `docs/design/{flows,wireframes,tokens,components}`:
- Keep current accepted design in root as `*-latest.md` and `*-latest-*.svg`.
- For each decision, store `.md` description plus `.svg` artifacts.
- Do not create markdown-only decisions without visual artifacts.
