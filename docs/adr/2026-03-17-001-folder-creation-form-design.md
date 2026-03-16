# 2026-03-17-001 — Folder creation form: full-page form approach

**Status:** Decided
**Date:** 2026-03-17

---

## Issue

The file browser supports folder navigation but provides no way to create new folders.
The "New folder" button in the content header is visually present but disabled.
Three interaction patterns were candidates for the creation flow:

1. Full-page dedicated form (`GET /folders/new` + `POST /folders`)
2. Inline Turbo Frame dialog (overlay on the file browser page)
3. Inline row/card edit in the file grid (Finder-style rename-in-place)

---

## Decision

**Full-page dedicated form** (Option A).

`GET /folders/new` renders a named input form inside the existing `files-page` app shell.
`POST /folders` creates the folder and redirects to its contents.
Folder context (parent) is threaded as a hidden `parent_id` field.

---

## Assumptions

- Folder creation is a low-frequency operation; full-page navigation is acceptable.
- No progress feedback or file-picker behavior is required for this form.
- The parent folder is always owned by the current user; parent context is validated server-side.
- No folder-creation form is needed on mobile bottom-nav — the same URL works on all viewports.

---

## Constraints

- The project follows HTML-first / Stimulus-deferral principles (ADR-001, ADR-002).
  No new Turbo Frame or Stimulus infrastructure should be introduced for this slice.
- The `folders` resource name must not collide with the `files` resource in routes.
- Folder ownership is set server-side from `current_user`; `owner_id` must never come from request params.

---

## Positions

### Option A — Full-page form (chosen)

Dedicated `GET /folders/new` + `POST /folders` page. Mirrors the upload form layout exactly:
same app shell, name text input, Create Folder / Cancel buttons, breadcrumbs for context.

**Pros:** zero new JavaScript; consistent with existing upload form pattern; identical error handling;
easily upgradeable to a Turbo Frame later without changing the controller.
**Cons:** full-page navigation for an action that could be inline; acceptable at MVP scale.

### Option B — Inline Turbo Frame dialog (rejected)

Clicking "New folder" opens a `<turbo-frame>` that lazy-loads the creation form as an overlay.

**Pros:** stays on the same page; smooth UX; no full-page reload.
**Cons:** requires Turbo Frame targeting in the index view; non-trivial error handling for 422 re-render
within a frame; introduces Turbo Frame dependency before it is proven needed; contradicts
the Stimulus-deferral principle for this feature slice.

### Option C — Inline row/card edit in grid (rejected)

Clicking "New folder" inserts an editable card in the file grid with an input field for the name.

**Pros:** most native-feeling (like Finder / Windows Explorer).
**Cons:** requires a dedicated Stimulus controller for inline editing; complicates grid rendering;
not aligned with MVP simplicity goals.

---

## Argument

Option A is the minimum-viable approach that reuses all existing infrastructure. The upload form
(ADR-006) established this exact pattern and it works well. Folder creation is a low-frequency
operation — navigating to a dedicated page is not a meaningful UX regression at MVP scale.

The main trade-off is a full-page navigation for a simple action. This is explicitly the HTML-first
trade-off the project accepts until real usage patterns justify the upgrade to Option B.

---

## Implications

- **`FoldersController`** — new controller with `new` and `create` actions.
- **`FolderPolicy`** — new Pundit policy: `new?` / `create?` returns `user.present?`.
- **Routes** — add `resources :folders, only: %i[new create]`.
- **`app/views/folders/new.html.erb`** — new folder creation form; reuses `files-page` CSS shell.
- **`app/views/files/index.html.erb`** — enable the "New folder" button (was disabled); wire to `new_folder_path`.
- **`app/assets/stylesheets/application.css`** — reuse `.files-upload-*` classes; no new classes needed.
- **Follow-up:** upgrade to Turbo Frame inline dialog when inline UX is validated by usage.
- **Follow-up:** add folder rename and delete once creation is stable.

---

## Related Decisions

- [2026-03-14-001](./2026-03-14-001-html-first-interface-and-defer-rest-api-implementation.md) — HTML-first strategy
- [2026-03-14-002](./2026-03-14-002-html-first-stimulus-structure-and-ui-endpoints-template.md) — Stimulus deferral principle
- [2026-03-14-004](./2026-03-14-004-folder-model-and-real-file-browser-data.md) — Folder model (parent-child hierarchy)
- [2026-03-14-006](./2026-03-14-006-file-download-and-upload-mvc.md) — Upload form pattern being mirrored

---

## Related Requirements

- Authenticated users can create folders in their personal storage (root or inside owned folder).
- The folder name is required and validated (max 255 chars).
- Parent context is preserved through the creation flow via `parent_id`.
- Authorization errors redirect to files index with an alert flash.

---

## Related Artifacts

- `app/controllers/folders_controller.rb`
- `app/policies/folder_policy.rb`
- `app/views/folders/new.html.erb`
- `app/views/files/index.html.erb`
- `config/routes.rb`
- `spec/requests/folders_spec.rb`
- `spec/policies/folder_policy_spec.rb`
- `docs/design/wireframes/folder-creation-wireframes.md`
- `docs/design/wireframes/folder-creation-desktop.svg`
- `docs/design/wireframes/folder-creation-mobile.svg`
