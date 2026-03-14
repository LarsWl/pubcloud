# Authentication Flow

- Scope: sign-in and sign-out navigation for the MVP file browser.
- ADR link: [2026-03-14-001](../../adr/2026-03-14-001-html-first-interface-and-defer-rest-api-implementation.md)

## SVG Artifact

- [auth-flow.svg](./auth-flow.svg)

## Flow Description

### Sign in

```
Unauthenticated visit / redirect
  → GET /users/sign_in (sign-in form rendered)
  → User submits: POST /users/sign_in
    → Valid credentials   → redirect to root_path (Files / Dashboard)
    → Invalid credentials → re-render GET /users/sign_in + flash alert
```

The re-render loop runs until credentials are accepted or the user abandons.

### Sign out

```
Authenticated user triggers sign out
  → DELETE /users/sign_out
  → redirect to GET /users/sign_in
```

## Key Constraints

- No self-registration path — invite-only onboarding (see ADR 2026-03-13-003)
- No password reset in MVP — deferred until owner explicitly needs it
- Devise handles all auth state; no custom session logic in the application layer
- After sign-in, Devise redirects to `stored_location_for(:user)` or `root_path`
