# Pubcloud Rails App

Rails application for a private family cloud.

## Baseline

- Ruby: `4.0.1`
- Rails: `8.1.2`
- Database: `PostgreSQL`
- Auth: `Devise` (invite-only onboarding)
- App runtime (local): `docker compose`

## Local Start (Docker)

1. Create env file:
   - `cp .env.example .env`
2. Build and start services:
   - `docker compose up --build`
3. Open:
   - `http://localhost:3000`

4. Seed first admin:
   - `SEED_ADMIN_EMAIL=admin@example.com SEED_ADMIN_PASSWORD=change-me bundle exec rails db:seed`

`docker-compose.yml` starts:
- `web` (Rails app)
- `db` (PostgreSQL 16)

The web container runs:
- `bundle check || bundle install`
- `bin/rails db:prepare`
- `bin/rails server`

## Invite-Only Flow (MVP)

- Self-registration route is disabled.
- Admin creates invitation in `/admin/invitations`.
- Invite link is valid for `24h`.
- Invited user sets password at `/invite/:token`.
- Accepted invitation creates a user and records an audit event.

## Admin Access

- `admin` can access:
  - `/admin/invitations`
  - `/admin/audit_events`
- `admin` cannot read user files implicitly (to be enforced at file ACL layer).

## Metrics

Run basic storage metrics in console:
- `bundle exec rails metrics:storage`

## Database Config

`config/database.yml` uses these env vars:
- `DB_HOST`
- `DB_PORT`
- `DB_NAME`
- `DB_TEST_NAME`
- `DB_USER`
- `DB_PASSWORD`

## Current MVP Direction

- private-by-default file access
- temporary signed links (`24h`) for files/folders
- global roles: `admin`, `user`
- soft delete with `30`-day retention

See architecture decisions in `docs/adr/`.
