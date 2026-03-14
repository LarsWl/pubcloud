# 2026-03-14-004 — Separate Folder model and real DB data in FilesController

**Status:** Decided
**Date:** 2026-03-14

---

## Issue

`FilesController#index` was backed by hardcoded constants (`FILE_CARDS`, `BASE_TREE`, `FORBIDDEN_TREE`).
The design specified a hierarchical folder structure, but `stored_files` had no schema support for folders.
A data model decision was needed: how should folders be represented and which entity owns them?

---

## Decision

Introduce a dedicated `Folder` model with owner, optional parent, and soft-delete marker.
`StoredFile` receives a nullable `folder_id` FK pointing to `folders`.
`FilesController#index` is rewritten to query the database; hardcoded stubs are removed.
A `StoredFileCard` PORO presenter isolates formatting logic from the controller.

---

## Assumptions

- Folders are private to the owner. No cross-user folder grants in MVP.
- `StoredFile` always represents a file (never a folder). Folders are a separate model.
- Active Storage file attachments remain on `StoredFile`; `Folder` carries no blob.
- Folder hierarchy is shallow in MVP (2 levels covers all current design frames).
- The `accessible_by` scope on `StoredFile` (owner + FileGrant) is unchanged.

---

## Constraints

- Must keep `@cards` / `@folder_tree` hash formats compatible with the existing ERB view.
- No upload UI, sharing UI, or folder-level grants in this slice.
- Folder access is owner-only; forbidden state when `folder_id` does not belong to the user.

---

## Positions

### Position 1 — `kind` column on `StoredFile` (rejected)

Add `kind: :folder | :file` and `parent_id` self-reference on `stored_files`.

**Pros:** single table, simpler queries.
**Cons:** folders carry the same blob and grant columns as files (wasted schema); grant logic and folder
logic entangle; deleting a folder means deleting its contained files by convention, not FK cascade.

### Position 2 — Polymorphic `Node` base model (rejected)

Single `nodes` STI table with type discriminator.

**Pros:** uniform tree queries.
**Cons:** STI adds conceptual overhead for a two-level hierarchy; the two types have incompatible
column sets (blobs vs. tree structure); overkill for MVP.

### Position 3 — Separate `Folder` model + FK on `StoredFile` (chosen)

`folders` table: name, owner_id, parent_id (self-ref), deleted_at.
`stored_files` gets a nullable `folder_id`.

**Pros:** clean separation of concerns; `StoredFile` stays a file; FK cascade and nullify
behaviour maps to natural file system semantics; owner-only access on folders is simple to enforce;
grants on files remain unchanged.
**Cons:** joins required when listing files in a folder—acceptable at MVP scale.

---

## Argument

Position 3 keeps the two entities cleanly separate. `StoredFile` is a file with a blob and ACL grants.
`Folder` is a organisational container owned by one user. The schema cost is one nullable bigint FK
on `stored_files` and a self-referential FK on `folders`. The access model stays owner-only for
folders, which matches the MVP privacy requirement and defers multi-user folder sharing to a future
decision when an explicit need arises.

The presenter pattern (`StoredFileCard`) keeps formatting out of the controller while preserving the
hash contract the view already consumes.

---

## Implications

- **New table `folders`** — `name`, `owner_id`, `parent_id` (nullable self-ref), `deleted_at`, timestamps.
- **`stored_files` migration** — adds nullable `folder_id` bigint FK.
- **`Folder` model** — validations, `active` / `at_root` / `in_folder` / `owned_by` scopes, `owner?` helper.
- **`StoredFile` model** — adds `belongs_to :folder, optional: true` and `in_folder` scope.
- **`User` model** — adds `has_many :folders`.
- **`StoredFileCard` presenter** — encapsulates hash serialisation (id, name, kind, meta, content_type, modified_on).
- **`FilesController#index`** — removes all constants; real DB queries via `accessible_by`, `in_folder`, `build_folder_tree`.
- **View** — folder-tree items changed from static `<span>` to `link_to` for navigation; no structural changes.
- **Forbidden state** — triggered by real access check (`folder_id` present but not owned), not a mock `?state=` param.
- **Folder-level grants** deferred — not in scope; access remains owner-only until a separate decision.
- **Test coverage** — `spec/models/folder_spec.rb`, `spec/presenters/stored_file_card_spec.rb`, rewritten
  `spec/requests/files_spec.rb`, additions to `spec/models/stored_file_spec.rb`.

---

## Related Decisions

- [2026-03-12-005](./2026-03-12-005-rails-active-storage-and-acl-metadata.md) — Active Storage with application-level ACLs (unchanged)
- [2026-03-13-003](./2026-03-13-003-mvp-access-model-and-invite-only-onboarding.md) — MVP access model (owner + grant basis preserved)
- [2026-03-14-003](./2026-03-14-003-mvp-file-browser-visual-and-navigation-architecture.md) — file browser navigation architecture (this ADR operationalises it)

---

## Related Requirements

- Personal cloud file browsing with folder hierarchy.
- Owner-controlled access — no unintended cross-user visibility.
- Forbidden state for unauthorised folder access.
- Real DB data replacing static mockup stubs.

---

## Related Artifacts

- `db/migrate/20260314000001_create_folders.rb`
- `db/migrate/20260314000002_add_folder_id_to_stored_files.rb`
- `app/models/folder.rb`
- `app/models/stored_file.rb`
- `app/models/user.rb`
- `app/presenters/stored_file_card.rb`
- `app/controllers/files_controller.rb`
- `app/views/files/index.html.erb`
- `docs/uml/mvp-domain-model.puml`

---

## Notes

Folder-level grants (sharing a folder with another user) are an explicit non-goal of this slice.
When that requirement surfaces, a separate ADR and a `FolderGrant` model (or polymorphic grant)
should be decided before implementation begins.
