# Sign-in Page Wireframes

- ADR link: [2026-03-14-003](../../adr/2026-03-14-003-mvp-file-browser-visual-and-navigation-architecture.md)
- Scope: sign-in page layout for invite-only private family cloud.

## SVG Artifacts

- [sign-in-wireframe-desktop.svg](./sign-in-wireframe-desktop.svg) — desktop default state (1440 × 900)
- [sign-in-wireframe-mobile.svg](./sign-in-wireframe-mobile.svg) — mobile default state (390 × 844)
- [sign-in-wireframe-states.svg](./sign-in-wireframe-states.svg) — page states: default, alert, submitting

## Decision: Option A — Centered card

Full-page `--color-surface-app` background. White card centered vertically and horizontally.
No header chrome before authentication. No split panel. No illustration.

**Rationale:** A private invite-only family service is best served by calm simplicity.
A centered card focuses attention on the form, avoids decorative complexity, and stays visually
consistent via shared design tokens without requiring the authenticated header before login.

## Layout Spec

| Element | Value |
|---|---|
| Page background | `--color-surface-app` (#f5f7fb) |
| Card size | 400 × 360 px desktop; 342 × 360 px mobile (full-width minus 24px gutters) |
| Card style | `--color-surface-panel`, `--shadow-sm`, `--radius-lg` (14px) |
| Card inner padding | 36px L/R desktop; 28px mobile |
| Brand | "PubCloud" 28px bold `--color-text-primary`, text-anchor: center |
| Subhead | "Sign in to continue" 13px `--color-text-secondary`, text-anchor: center |
| Field height | 40px, `--radius-sm`, `--color-border-default` stroke |
| Field label | 12px semibold `--color-text-primary` |
| Remember me | Native checkbox + 13px label |
| Sign in button | Full content width, 44px height, `--radius-md`, `--color-accent-primary` |
| Footer note | "Access by invitation only" 12px `--color-text-secondary`, centered |

## Alert State

Flash alert renders **inside the card**, above the email field:
- Background: `#fee2e2`
- Border: `#fca5a5`
- Text: `--color-feedback-danger` (#b91c1c)
- Role: `role="alert"` for screen reader announcement

## What Is Absent (intentional)

- No "Create account" or "Sign up" link — invite-only, no self-registration
- No "Forgot password" link in MVP — owner-controlled service, password reset deferred
- No OAuth / social login buttons
- No decorative background imagery or illustration

## Mobile Behavior

- Card fills available width with 24px gutters (342px on 390px screen)
- Same element order and spacing, scaled to mobile content width
- Button 44px height satisfies minimum tap target
