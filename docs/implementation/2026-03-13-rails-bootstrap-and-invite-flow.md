# Rails Bootstrap and Invite Flow (2026-03-13)

## Scope

This document describes what is implemented in the first Rails bootstrap slice:

- Rails app scaffold with Docker-based local run path
- PostgreSQL setup via environment-based configuration
- Devise authentication with `invite-only` onboarding
- Global roles: `admin` and `user`
- Admin UI for invitation issuing and audit log viewing
- Initial audit event tracking for invitation lifecycle
- Basic storage metrics rake task

## Stack Baseline

- Ruby: `4.0.1`
- Rails: `8.1.2`
- DB: `PostgreSQL`
- Auth: `Devise`
- Tests: `RSpec`

## Domain Model (Current)

- `User`
  - Devise-backed authentication
  - `global_role`: `user` or `admin`
  - can issue invitations
  - can be actor in audit events
- `Invitation`
  - invite target email
  - secure token digest (`SHA256`)
  - expiration timestamp (default flow uses 24 hours)
  - accepted timestamp
  - target global role for created user
  - belongs to inviter (`User`)
- `AuditEvent`
  - action name (`invitation.created`, `invitation.accepted`, ...)
  - actor (`User`, optional)
  - polymorphic auditable target
  - metadata JSON payload

## Main Routes

- `GET /users/sign_in` - Devise sign in
- `GET /invite/:token` - invitation acceptance page
- `POST /invite/:token` - create account from invitation
- `GET /admin/invitations` - admin invitation list
- `GET /admin/invitations/new` - admin invitation form
- `POST /admin/invitations` - issue invitation
- `GET /admin/audit_events` - admin audit events
- `GET /` - dashboard (auth required by controller)

Registration route (`/users/sign_up`) is intentionally disabled.

## Services

- `Invitations::Issue`
  - generates a random token
  - stores digest in DB
  - creates `Invitation`
  - writes audit event
  - returns plain token for one-time delivery to admin UI
- `Invitations::Accept`
  - resolves invitation by token digest
  - validates invitation activity (not accepted, not expired)
  - creates user with role from invitation
  - marks invitation accepted
  - writes audit event

## Admin Boundary

- `admin` can:
  - create invitations
  - view audit logs
- `admin` cannot implicitly read user file content (file ACL enforcement is a follow-up implementation slice)

## Operations

- Local run:
  - `./build/run_app.sh`
- Prepare DB:
  - `bundle exec rails db:prepare`
- Seed first admin:
  - `SEED_ADMIN_EMAIL=admin@example.com SEED_ADMIN_PASSWORD=change-me bundle exec rails db:seed`
- Storage metrics:
  - `bundle exec rails metrics:storage`

## Test Coverage (Current Slice)

- model specs:
  - user role behavior
  - invitation active/expired/accepted states
  - audit event validation
- service specs:
  - invitation issue success path
  - invitation accept success and expired-path failure
- request specs:
  - signup route disabled
  - unauthenticated root behavior
  - admin access guard
  - invitation acceptance endpoint flow

## Known Next Steps

- implement file/folder domain and ACL enforcement for private access + signed links
- implement soft delete retention and recovery workflow
- implement folder share links and file download policy checks
- add background jobs for retention cleanup and backup automation
