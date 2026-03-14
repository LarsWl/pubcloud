# Components Latest

- Version: `mvp-v3`
- Date: 2026-03-14
- ADR: [2026-03-14-003](../../adr/2026-03-14-003-mvp-file-browser-visual-and-navigation-architecture.md)

## Description

Current accepted component set covers core file browser navigation and content states:
- app top bar and mobile bottom tabs
- folder sidebar tree and folder drawer (updated: hover state added, link normalization fixed, Stimulus `folder-tree` controller)
- breadcrumbs, file grid, and file card
- selection action bar and state panels

## Changes in v3

- `SignInForm`: new component — centered card layout, flash alert, field and button states (see `sign-in-form-component.md`)

## Changes in v2

- `FolderSidebarTree`: fixed link rendering (color, text-decoration), added hover state with `--color-surface-muted` background, added Stimulus `folder-tree` controller as interaction layer
- Updated state board SVG to show all 4 tree item states: default, hover, active, forbidden

## Visual Artifacts

- [components-latest-states.svg](./components-latest-states.svg)
- [sign-in-form-states.svg](./sign-in-form-states.svg)
- [mvp-file-browser-components.md](./mvp-file-browser-components.md)
- [sign-in-form-component.md](./sign-in-form-component.md)
