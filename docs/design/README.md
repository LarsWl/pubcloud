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

## File Upload and Download Design Package (mvp-v3)

- ADR: [2026-03-14-005 file download and upload MVC](../adr/2026-03-14-005-file-download-and-upload-mvc.md)
- [wireframes/file-upload-download.md](./wireframes/file-upload-download.md) - upload form and Download link decision
- [wireframes/wireframes-latest-upload.svg](./wireframes/wireframes-latest-upload.svg) - composite: D-07 blank · D-08 error · M-04 mobile
- [wireframes/svg-mvp-v1/desktop-files-with-download.svg](./wireframes/svg-mvp-v1/desktop-files-with-download.svg) - D-06 file browser with Download links
- [wireframes/svg-mvp-v1/desktop-upload-form.svg](./wireframes/svg-mvp-v1/desktop-upload-form.svg) - D-07 desktop upload form blank
- [wireframes/svg-mvp-v1/desktop-upload-form-error.svg](./wireframes/svg-mvp-v1/desktop-upload-form-error.svg) - D-08 desktop upload form error
- [wireframes/svg-mvp-v1/mobile-upload-form.svg](./wireframes/svg-mvp-v1/mobile-upload-form.svg) - M-04 mobile upload form

## Folder Creation Form Design Package

- [wireframes/folder-creation-wireframes.md](./wireframes/folder-creation-wireframes.md) - frame inventory and token mapping for desktop/mobile
- [wireframes/folder-creation-desktop.svg](./wireframes/folder-creation-desktop.svg) - desktop frames (default, subfolder context, validation error)
- [wireframes/folder-creation-mobile.svg](./wireframes/folder-creation-mobile.svg) - mobile frames (default, validation error)

## Sign-in Page Design Package

- [flows/auth-flow.md](./flows/auth-flow.md) - authentication sign-in / sign-out flow
- [flows/auth-flow.svg](./flows/auth-flow.svg) - flow diagram
- [wireframes/sign-in-page.md](./wireframes/sign-in-page.md) - sign-in page layout decision (Option A: centered card)
- [wireframes/sign-in-wireframe-desktop.svg](./wireframes/sign-in-wireframe-desktop.svg) - desktop wireframe
- [wireframes/sign-in-wireframe-mobile.svg](./wireframes/sign-in-wireframe-mobile.svg) - mobile wireframe
- [wireframes/sign-in-wireframe-states.svg](./wireframes/sign-in-wireframe-states.svg) - page states board
- [components/sign-in-form-component.md](./components/sign-in-form-component.md) - SignInForm component spec
- [components/sign-in-form-states.svg](./components/sign-in-form-states.svg) - input and button states

## Latest Root Packages

- [flows/flows-latest.md](./flows/flows-latest.md)
- [flows/auth-flow.svg](./flows/auth-flow.svg)
- [wireframes/wireframes-latest.md](./wireframes/wireframes-latest.md) — mvp-v3
- [wireframes/wireframes-latest-desktop.svg](./wireframes/wireframes-latest-desktop.svg) — D-06 file browser with Download
- [wireframes/wireframes-latest-upload.svg](./wireframes/wireframes-latest-upload.svg) — upload form composite
- [wireframes/wireframes-latest-signin.svg](./wireframes/wireframes-latest-signin.svg)
- [tokens/tokens-latest.md](./tokens/tokens-latest.md)
- [components/components-latest.md](./components/components-latest.md)
- [components/sign-in-form-states.svg](./components/sign-in-form-states.svg)

## Rules

- Link major design decisions to ADR files in `docs/adr/`.
- Keep artifact names stable and incrementally update existing files.
- Prefer semantic tokens and explicit state documentation for components.
- Use SVG-first packaging in every design folder (`flows`, `wireframes`, `tokens`, `components`):
- keep root-level latest files: `*-latest.md` + `*-latest-*.svg`
- each decision must include both description (`.md`) and visual artifacts (`.svg`)
- do not keep markdown-only design decisions
