# Sign-in Page Implementation

**Date:** 2026-03-14
**Design reference:** [docs/design/wireframes/sign-in-page.md](../design/wireframes/sign-in-page.md)

## What Was Delivered

Implemented the approved Option A (centered card) sign-in page using a custom Devise view.
No custom Devise controller — only the view layer was overridden.

## Files Changed

| File | Action |
|---|---|
| `app/views/devise/sessions/new.html.erb` | Created — custom Devise sign-in view |
| `app/assets/stylesheets/application.css` | Updated — added `.auth-*` CSS block |
| `spec/requests/authentication_spec.rb` | Updated — 5 new request specs |

## Key Implementation Decisions

### `content_for :app_shell` pattern

The application layout uses a `content_for(:app_shell)` guard. Authenticated pages (file browser)
yield `:app_shell` to bypass the default flash/signed-in section and render their own shell.
The sign-in view uses the same pattern so the auth card is the only content — no authenticated
header chrome appears before the user logs in, and the flash alert renders inside the card.

### `.auth-*` CSS namespace

A dedicated `.auth-*` block was added after the existing `.files-*` block in `application.css`.
All values use existing design tokens from `:root` — no new tokens introduced.
`box-sizing: border-box` is scoped to `.auth-page *` (same pattern as `.files-page *`).

### Alert rendering

`alert` is rendered directly inside the card via `<% if alert.present? %>` using the
`role="alert"` attribute for screen reader announcement, matching the design spec.

### No sign-up link

Devise registrations are skipped in routes (`skip: [:registrations]`). The view intentionally
omits any "Create account" or "Sign up" text. This is covered by a regression spec.

## Tests Added

File: `spec/requests/authentication_spec.rb`

| Example | Behaviour |
|---|---|
| renders the PubCloud brand | GET `/users/sign_in` returns 200 with "PubCloud" |
| renders email and password fields | Response includes `type="email"` and `type="password"` |
| does not render a sign-up link | Response excludes "Sign up" and "Create account" |
| shows the invitation-only footer note | Response includes "Access by invitation only" |
| re-renders form with alert on bad credentials | POST with wrong creds renders `auth-alert` + "Invalid" |

## Test Run

```
bundle exec rspec spec/requests/authentication_spec.rb --format documentation
# 7 examples, 0 failures

bundle exec rspec spec/ --format progress
# 99 examples, 0 failures
```

## Non-Goals

- No Devise controller override — default Devise sessions controller handles all logic.
- No "Forgot password" link — deferred per design decision.
- No OAuth buttons.
- No mobile-specific layout changes beyond fluid card width via `padding: var(--space-4)` on `.auth-page`.
