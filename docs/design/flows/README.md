# Flows

Store Mermaid diagrams for:

- global navigation map
- key user journeys
- error/edge-state transitions when relevant

Each flow file should include:

- scope
- start and end states
- linked ADR reference when decision-driven
- decision description (`.md`) paired with SVG artifacts (`.svg`)

## Packaging Standard

- Keep root-level latest files: `flows-latest.md` and `flows-latest-*.svg`.
- For each flow decision, store a `.md` description and at least one `.svg` artifact.
- Keep Mermaid source for editable diagrams and SVG snapshots for review/import.

## Current Artifacts

- [flows-latest.md](./flows-latest.md) - latest accepted flow package description
- [flows-latest-overview.svg](./flows-latest-overview.svg) - latest accepted flow snapshot
- [mvp-file-browser-navigation.md](./mvp-file-browser-navigation.md) - global navigation map and desktop/mobile browse flows for MVP file browser
- [mvp-file-browser-navigation.svg](./mvp-file-browser-navigation.svg) - SVG artifact for MVP navigation decision
- [auth-flow.md](./auth-flow.md) - authentication sign-in and sign-out flow description
- [auth-flow.svg](./auth-flow.svg) - SVG diagram for authentication flow
