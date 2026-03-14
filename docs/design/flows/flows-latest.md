# Flows Latest

- Version: `mvp-v2`
- Date: 2026-03-14
- ADR: [2026-03-14-003](../../adr/2026-03-14-003-mvp-file-browser-visual-and-navigation-architecture.md)

## Description

Current accepted navigation model:
- top app bar for global sections (authenticated)
- left folder tree for filesystem context
- breadcrumbs for path navigation
- mobile bottom tabs + folder drawer
- authentication flow: unauthenticated redirect → sign-in form → credentials check → files or alert

## Visual Artifacts

- [flows-latest-overview.svg](./flows-latest-overview.svg)
- [auth-flow.svg](./auth-flow.svg)
- [mvp-file-browser-navigation.md](./mvp-file-browser-navigation.md)
- [auth-flow.md](./auth-flow.md)
