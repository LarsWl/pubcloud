# File Domain and ACL Models (2026-03-13)

## Scope

This slice implements the first backend-only file domain model with explicit ownership and share grants.

Implemented:

- Active Storage schema installation for attachment persistence
- `StoredFile` model with explicit `owner_id`
- `FileGrant` model for user-level shared access roles
- soft delete marker (`deleted_at`) and 30-day retention projection
- policy layer for file access boundaries (owner/grant-based, no implicit admin file visibility)
- model and policy RSpec coverage

Not implemented in this slice:

- file/folder browser controllers and views
- signed link generation/validation
- retention cleanup jobs for permanent deletion
- WebDAV endpoints

## Data Model

### `StoredFile`

- belongs to `owner` (`User`)
- has many `file_grants`
- has one Active Storage attachment (`file`)
- key fields: `name`, `deleted_at`

Behavior:

- private by default access semantics (only owner or granted user)
- `accessible_by(user)` returns active files owned by user or shared via grant
- upload size validation: max `200 GB`
- soft delete methods: `soft_delete!`, `restore!`
- retention projection: `purge_scheduled_at = deleted_at + 30 days`

### `FileGrant`

- belongs to `stored_file`
- belongs to `user`
- roles: `viewer`, `editor`
- optional TTL: `expires_at` (grant becomes inactive after expiration)
- uniqueness: one grant per `(stored_file_id, user_id)`
- owner cannot be duplicated as a grant principal

## Authorization Boundary

`StoredFilePolicy` enforces:

- `show?`: owner or explicit grant
- `update?`: owner or `editor` grant
- expired grants are ignored for all access checks
- `destroy?` / `restore?`: owner only
- admin account role does not imply file content access

## Schema Additions

- Active Storage tables (`active_storage_blobs`, `active_storage_attachments`, `active_storage_variant_records`)
- `stored_files` table
- `file_grants` table

## Tests Added

- `spec/models/stored_file_spec.rb`
- `spec/models/file_grant_spec.rb`
- `spec/policies/stored_file_policy_spec.rb`

Coverage includes:

- validations and enum behavior
- ACL query behavior (`accessible_by`)
- soft delete/restore behavior
- access checks (`can_view?`, `can_edit?`)
- policy permissions and scope behavior

## ADR Alignment

No new ADR was added in this slice.

This implementation follows existing decisions:

- `2026-03-12-005` (Active Storage + app-level ACL metadata)
- `2026-03-13-003` (private defaults, scoped admin powers, retention baseline)
