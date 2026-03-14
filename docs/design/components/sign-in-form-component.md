# SignInForm Component

- ADR link: [2026-03-14-003](../../adr/2026-03-14-003-mvp-file-browser-visual-and-navigation-architecture.md)
- Scope: behavior contract for the Devise sign-in form rendered in `devise/sessions/new.html.erb`.

## SVG Artifact

- [sign-in-form-states.svg](./sign-in-form-states.svg)

## `SignInForm`

- Purpose: authenticate the user via email + password.
- Variants: default (empty), alert (invalid credentials), submitting.
- States: empty, focused input, filled, error (field-level), submitting (button disabled).
- Accessibility notes:
  - All inputs use explicit `<label for="...">` — placeholder text is not a substitute for a label.
  - Flash alert rendered with `role="alert"` so screen readers announce the message.
  - Form is submittable via Enter key (native HTML form behavior).
  - Sign in button: minimum 44px height for mobile tap target.
  - Focus ring must be visible — do not suppress browser default outline.
- Content constraints: email field max 254 chars (RFC 5321); password field no max enforced by UI.
- Related preview path: `lookbook/auth/sign_in_form/*`.

## Field States

| State | Border | Background | Notes |
|---|---|---|---|
| Default / empty | `--color-border-default` | `--color-surface-panel` | Placeholder text in `--color-text-secondary` |
| Focused | `--color-accent-primary` 1.5px | `--color-surface-panel` | Focus ring visible |
| Filled | `--color-border-default` | `--color-surface-panel` | User value in `--color-text-primary` |
| Error | `--color-feedback-danger` 1.5px | `--color-surface-panel` | Alert message above form, not inline per field |

## Button States

| State | Background | Text | Cursor |
|---|---|---|---|
| Default | `--color-accent-primary` | white | pointer |
| Loading / submitting | `--color-surface-muted` | `--color-text-secondary` "Signing in…" | not-allowed |

## Alert Banner

Appears **above the email field, inside the card** when Devise flash alert is present.

```erb
<% if alert.present? %>
  <div role="alert" class="auth-alert">
    <%= alert %>
  </div>
<% end %>
```

CSS class `auth-alert`: background `#fee2e2`, border `#fca5a5`, text `--color-feedback-danger`,
border-radius `--radius-sm`, padding `--space-2` `--space-3`.

## What Is Absent (intentional)

- No "Forgot password?" link — deferred for MVP.
- No "Create account" link — invite-only service.
- No OAuth buttons.
- No inline per-field error messages — single flash alert covers the invalid credentials case.
