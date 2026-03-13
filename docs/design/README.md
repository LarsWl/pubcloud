# Design Documentation Index

This directory stores formal UI/UX artifacts for the project.

## Structure

- [flows/README.md](./flows/README.md) - information architecture and interaction flows (Mermaid)
- [wireframes/README.md](./wireframes/README.md) - SVG wireframe packages and exported snapshots
- [tokens/README.md](./tokens/README.md) - design token specifications
- [components/README.md](./components/README.md) - component behavior and Lookbook mapping notes

## Current Decision Baseline

- ADR: [2026-03-14-003 MVP file browser visual direction and navigation architecture](../adr/2026-03-14-003-mvp-file-browser-visual-and-navigation-architecture.md)

## MVP File Browser Design Package

- [flows/mvp-file-browser-navigation.md](./flows/mvp-file-browser-navigation.md) - concrete desktop/mobile navigation maps and key user journeys
- [wireframes/mvp-file-browser-wireframes.md](./wireframes/mvp-file-browser-wireframes.md) - frame inventory for desktop/mobile with state coverage
- [tokens/mvp-file-browser-tokens.md](./tokens/mvp-file-browser-tokens.md) - semantic visual tokens for the MVP file browser
- [components/mvp-file-browser-components.md](./components/mvp-file-browser-components.md) - implementation-ready behavior specs for core UI components

## Latest Root Packages

- [flows/flows-latest.md](./flows/flows-latest.md)
- [wireframes/wireframes-latest.md](./wireframes/wireframes-latest.md)
- [tokens/tokens-latest.md](./tokens/tokens-latest.md)
- [components/components-latest.md](./components/components-latest.md)

## Rules

- Link major design decisions to ADR files in `docs/adr/`.
- Keep artifact names stable and incrementally update existing files.
- Prefer semantic tokens and explicit state documentation for components.
- Use SVG-first packaging in every design folder (`flows`, `wireframes`, `tokens`, `components`):
- keep root-level latest files: `*-latest.md` + `*-latest-*.svg`
- each decision must include both description (`.md`) and visual artifacts (`.svg`)
- do not keep markdown-only design decisions
