# Implementation Note: Folder Model and Real File Browser Data

**Date:** 2026-03-14
**ADR:** [2026-03-14-004](../adr/2026-03-14-004-folder-model-and-real-file-browser-data.md)

---

## What Was Delivered

Replaced hardcoded mockup data in `FilesController#index` with real database queries backed
by a new `Folder` model and a nullable `folder_id` FK on `stored_files`.

---

## Schema Changes

### `folders` table (new)

| Column | Type | Notes |
|---|---|---|
| id | bigint PK | |
| name | string NOT NULL | max 255 chars |
| owner_id | bigint FK → users | |
| parent_id | bigint FK → folders | null = root folder |
| deleted_at | datetime | soft delete marker |
| created_at / updated_at | datetime | |

Indexes: `owner_id`, `(parent_id, deleted_at)`.

### `stored_files` table (modified)

| Column | Type | Notes |
|---|---|---|
| folder_id | bigint FK → folders | nullable; null = root |

Index: `(folder_id, deleted_at)`.

---

## New Models

### `Folder` (`app/models/folder.rb`)

- `belongs_to :owner` (User)
- `belongs_to :parent` (Folder, optional)
- `has_many :subfolders` (Folder, dependent: :destroy)
- `has_many :stored_files` (dependent: :nullify)
- Validations: `name` presence, max 255
- Scopes: `active`, `at_root`, `in_folder(id)`, `owned_by(user)`
- Helpers: `deleted?`, `active?`, `owner?(user)`

### `StoredFileCard` (`app/presenters/stored_file_card.rb`)

PORO presenter. Converts a `StoredFile` record to the hash consumed by the view:
`{ id:, name:, kind: :file, meta:, content_type:, modified_on: }`.

Formats byte size with `format_bytes` (B / KB / MB / GB). Returns `"—"` when no attachment.

---

## Model Updates

### `StoredFile`

- Added `belongs_to :folder, optional: true`
- Added `scope :in_folder, ->(id) { where(folder_id: id) }`

### `User`

- Added `has_many :folders, foreign_key: :owner_id, inverse_of: :owner`

---

## Controller: `FilesController#index`

Removed all constants. New flow:

1. `resolve_current_folder` — resolves `params[:folder_id]` against `Folder.active.owned_by(current_user)`. If the folder_id is present but not found → forbidden state.
2. `build_cards(folder)` — queries `StoredFile.accessible_by(current_user).in_folder(folder&.id)`, maps through `StoredFileCard`.
3. `build_breadcrumbs(folder)` — walks `folder.parent` chain upward; prepends `"Home"`.
4. `build_folder_tree(current_folder)` — builds a flat array of `{ label:, depth:, active:, id: }` nodes: Home node first, then root folders alphabetically, with children of the active root expanded.

Forbidden state sets `@forbidden_state = true` and returns early; the view renders the access-denied panel.

---

## View Changes

- Folder-tree `<span>` elements replaced with `link_to` generating navigation links.
  - Node with `id:` → `files_path(folder_id: id)`
  - Home node (`id: nil`) → `files_path`
- No other structural changes; `@cards` / `@folder_tree` hash formats unchanged.

---

## Test Coverage

Commands run:

```bash
docker compose run --rm -e RAILS_ENV=test web bundle exec rspec \
  spec/models/folder_spec.rb \
  spec/presenters/stored_file_card_spec.rb \
  spec/requests/files_spec.rb \
  spec/models/stored_file_spec.rb

# 36 examples, 0 failures

docker compose run --rm -e RAILS_ENV=test web bundle exec rspec
# 68 examples, 0 failures
```

### New specs

- `spec/models/folder_spec.rb` — validations, associations, all four scopes, `owner?`, `deleted?`/`active?`
- `spec/presenters/stored_file_card_spec.rb` — `to_h` keys, MB formatting, missing attachment (`"—"`), kind symbol

### Updated specs

- `spec/requests/files_spec.rb` — rewritten: unauthenticated redirect; root view (Home breadcrumb, own files only, nested files hidden); folder navigation (breadcrumbs, filtered contents, nested path); forbidden (other user's folder, non-existent id)
- `spec/models/stored_file_spec.rb` — added `folder` association and `in_folder` scope tests

---

## Seeds (`db/seeds.rb`)

Updated to create folder hierarchy and attach placeholder files:

- Root folders: Family, Work, Archive
- Nested: Photos (in Family), Videos (in Family), Receipts (in Work)
- 4 × JPEG placeholders inside Photos with `StringIO` attachments

---

## Out of Scope

- Folder-level grants (sharing a folder with another user)
- Folder create / rename / delete UI
- File upload UI
- Multi-select Stimulus wiring
- Search
