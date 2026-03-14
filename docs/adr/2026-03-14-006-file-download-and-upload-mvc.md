# 2026-03-14-006 — File download and upload: MVC approach and serving strategy

**Status:** Decided
**Date:** 2026-03-14

---

## Issue

After the file browser was wired to real database data (ADR-004), users had no way to download or
upload files. Three interlinked decisions needed to be made before implementing these operations:

1. How to serve a file download — through Rails (auth-gated `send_data`) or via a signed storage URL redirect?
2. Where to place Pundit authorization enforcement — in each controller individually or at ApplicationController level?
3. What UI pattern to use for upload — a dedicated page (full-page form) or an inline Turbo Frame / modal?

All three needed to be resolved together because the upload form, the authorization hook, and the
download serving strategy each affect the controller structure.

---

## Decision

**Download:** serve files through Rails using `send_data` with `Active Storage blob.download`. Authorization
is enforced in the controller via `StoredFilePolicy#download?` before the blob is read.

**Pundit setup:** include `Pundit::Authorization` in `ApplicationController` with a single
`rescue_from Pundit::NotAuthorizedError` handler that redirects to `files_path` with an alert flash.

**Upload:** a dedicated page (`GET /files/new` + `POST /files`) with a plain HTML multipart form.
No Stimulus controller required for MVP. Folder context is threaded as a hidden field.

**Policy additions:** `download?` aliases `show?`; `create?` returns `user.present?` (any authenticated
user may upload their own files).

---

## Assumptions

- Files are small enough for MVP usage that loading a blob into memory with `send_data` is acceptable.
  (Maximum enforced size is 200 GB, but practical uploads in a personal cloud context are kilobytes to
  low gigabytes.)
- The upload form does not need progress feedback or drag-and-drop in MVP.
- Authorization errors anywhere in the app should redirect to the files index rather than render a
  custom 403 page; the personal cloud audience is small and trusted.
- A file must have an Active Storage attachment to be downloadable; records without an attachment
  are an edge case handled with a redirect and an alert.

---

## Constraints

- Upload ownership is set server-side from `current_user`; `owner_id` must never come from request params.
- The `files` resource name diverges from the `StoredFile` model name, so `form_with` requires an
  explicit `url: files_path` to avoid a routing mismatch.
- `send_data` loads the entire blob into process memory; this is a known limitation for large files
  and is flagged as a follow-up concern.

---

## Positions

### Position A — Redirect to Active Storage signed URL (rejected for download)

`redirect_to rails_blob_url(file.file, disposition: "attachment")` generates a short-lived signed
URL and delegates serving to the Active Storage controller.

**Pros:** no memory pressure; works with S3/GCS without code changes; Rails standard.
**Cons:** the signed URL is accessible to anyone who obtains it (even for the 5-minute window);
bypasses our Pundit policy after the redirect, relying solely on the pre-redirect check; signed URL
handling differs by storage backend and requires `allow_other_host: true` for cloud backends in production.

For a personal cloud where authorization integrity is a first-order concern, keeping the entire
download inside the authenticated request cycle is preferred at MVP scale.

### Position B — `send_data` through Rails (chosen for download)

`send_data stored_file.file.download, filename:, content_type:, disposition: "attachment"`.

**Pros:** authorization enforced end-to-end; works identically regardless of storage backend; no
signed-URL plumbing; simple implementation.
**Cons:** loads the full blob into memory; not suitable at scale for large files.

**Follow-up:** replace `blob.download` with `send_file` + disk path (for disk service) or
`redirect_to` signed URL (for cloud service) once file sizes justify it.

### Position C — Turbo Frame inline upload (rejected for upload)

The Upload button opens a `<turbo-frame>` that lazy-loads the upload form in place.

**Pros:** stays on the same page; smooth UX.
**Cons:** requires Stimulus wiring to handle frame targeting; introduces a Turbo Frame dependency
before any Stimulus infrastructure exists in the project; non-trivial error handling for 422 re-render
within a frame. Deferring Stimulus to the next iteration is the HTML-first principle.

### Position D — Dedicated `GET /files/new` page (chosen for upload)

Standard Rails `new` / `create` resource flow. Full-page form with folder context via `?folder_id=`.
Cancel link returns to the originating folder.

**Pros:** zero JavaScript; follows existing project Stimulus-deferral principle; identical error
handling pattern to the invitation flow already in the project; easily upgradeable to a Turbo Frame
later without changing the controller.
**Cons:** full-page navigation for an action that could be inline; acceptable at MVP scale.

### Position E — Per-controller Pundit include (rejected for authorization setup)

Include `Pundit::Authorization` only in `FilesController`.

**Pros:** narrower scope.
**Cons:** `rescue_from` would need duplication across every controller that uses `authorize`; as
`AdminController` and future controllers gain policy checks, a global handler in `ApplicationController`
avoids repetition. The personal cloud has a single Rails app with homogeneous authorization requirements.

---

## Argument

The three decisions reinforce each other. Serving through Rails (Position B) requires a Pundit check
in the controller, which requires `Pundit::Authorization` in `ApplicationController` (avoiding repetition
across controllers). The upload form (Position D) avoids new frontend infrastructure while staying
consistent with the HTML-first strategy from ADR-001 and ADR-002. Together they deliver a complete,
tested upload/download feature with minimal new dependencies.

The main known risk — memory pressure from `send_data` — is bounded by the 200 GB upload limit,
real-world usage patterns of a personal cloud, and a clear follow-up path when the risk materialises.

---

## Implications

- **`ApplicationController`** gains `include Pundit::Authorization` and `rescue_from Pundit::NotAuthorizedError`.
- **`StoredFilePolicy`** gains `download?` (aliases `show?`) and `create?` (`user.present?`).
- **`FilesController`** gains `download`, `new`, `create` actions and a `file_params` strong-parameters helper.
- **Routes** — `resources :files` expanded to `only: %i[index new create]` plus a `member { get :download }` block.
- **`app/views/files/new.html.erb`** — new upload form view; reuses existing `files-page` CSS shell.
- **`app/views/files/index.html.erb`** — Upload button wired to `new_file_path`; per-card Download link added.
- **`app/assets/stylesheets/application.css`** — new `.files-upload-*` and `.files-card-download-link` classes.
- **Follow-up:** replace `send_data` with streaming for large files.
- **Follow-up:** validate that `folder_id` belongs to `current_user` before associating on upload.
- **Follow-up:** Stimulus upload controller for progress feedback when the feature is needed.

---

## Related Decisions

- [2026-03-14-001](./2026-03-14-001-html-first-interface-and-defer-rest-api-implementation.md) — HTML-first strategy (upload form uses plain form, no API endpoint)
- [2026-03-14-002](./2026-03-14-002-html-first-stimulus-structure-and-ui-endpoints-template.md) — Stimulus deferral principle (no Stimulus for this slice)
- [2026-03-14-004](./2026-03-14-004-folder-model-and-real-file-browser-data.md) — Folder model (folder context on upload)
- [2026-03-12-005](./2026-03-12-005-rails-active-storage-and-acl-metadata.md) — Active Storage as blob store (used by download)
- [2026-03-13-003](./2026-03-13-003-mvp-access-model-and-invite-only-onboarding.md) — MVP access model (download respects owner + FileGrant)

---

## Related Requirements

- Authenticated users can upload files to their personal storage.
- Authenticated users and grant holders can download files they have access to.
- Unauthenticated and unauthorized requests are rejected before any blob data is read.
- Folder context is preserved across the upload flow.

---

## Related Artifacts

- `app/controllers/application_controller.rb`
- `app/controllers/files_controller.rb`
- `app/policies/stored_file_policy.rb`
- `app/views/files/new.html.erb`
- `app/views/files/index.html.erb`
- `app/assets/stylesheets/application.css`
- `config/routes.rb`
- `spec/requests/files_spec.rb`
- `spec/policies/stored_file_policy_spec.rb`
- `docs/uml/file-download-upload-sequence.puml`

---

## Related Principles

- Authorization first — no blob data leaves the application before the policy check passes.
- HTML-first — no JavaScript required for core upload/download operations.
- Controllers stay thin — no domain logic in the controller; policy and model handle all rules.

---

## Notes

`send_data` memory concern is well-understood and acceptable for the current audience (personal cloud,
small trusted user base). The follow-up path to `send_file` or signed URL redirect should be
triggered when files regularly exceed a few hundred megabytes or when the app is under concurrent load.
