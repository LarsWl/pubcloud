# Design Artifacts Template

Use this checklist to keep design output formal and implementation-ready.

## 1) ADR (decision record)

Minimum sections:
- Issue
- Decision
- Assumptions
- Constraints
- Options/positions
- Argument
- Implications
- Related artifacts

## 2) Mermaid flows

At minimum:
- global navigation map
- primary user flow (browse -> open -> share/download)

Example skeleton:

```mermaid
flowchart LR
  A[Dashboard] --> B[Files]
  B --> C[Folder]
  C --> D[File Preview]
  D --> E[Share]
```

## 3) Penpot board plan

Prepare frames for:
- Desktop: app shell, file grid, folder view, details panel
- Mobile: top bar, tabs, folder drawer, file actions
- States: empty, loading, error, permission denied

## 4) Design tokens

Define at least:
- color tokens (surface/text/border/accent)
- spacing scale
- type scale
- radius/shadow/motion basics

Use semantic naming and mapping notes:
- token name
- value
- usage
- component examples

## 5) Lookbook component spec

For each key component document:
- purpose
- variants
- states (default/hover/focus/disabled/error)
- accessibility notes
- data/content constraints
