# Files List UI Mockups (2026-03-14)

## Scope

This slice implements the first HTML mockup screens for the Files list page.

Implemented:

- `FilesController#index` and `/files` route
- desktop file browser shell:
  - top app bar with global navigation
  - left folder tree
  - breadcrumb + page header
  - file/folder card grid
- mobile responsive shell:
  - compact top bar
  - mobile bottom tabs
  - folder drawer visual pattern
  - file action sheet visual pattern
- additional visual states for design handoff:
  - selected items state (`/files?state=selected`)
  - forbidden folder state (`/files?state=forbidden`)
- layout support for full-page app shell rendering via `content_for :app_shell`

Not implemented in this slice:

- upload workflow logic
- share link generation logic
- folder CRUD logic
- backend-driven folder tree data loading
- real file actions (download/move/remove/share)

## Design Alignment

Implementation follows:

- `docs/adr/2026-03-14-003-mvp-file-browser-visual-and-navigation-architecture.md`
- `docs/design/wireframes/mvp-file-browser-wireframes.md` (`D-01`, `D-03`, `D-05`, `M-01`, `M-02`, `M-03`)
- `docs/design/tokens/mvp-file-browser-tokens.md`
- `docs/design/components/mvp-file-browser-components.md`

## Technical Notes

- Mockup card and tree data are intentionally static constants in `FilesController`.
- Existing dashboard/auth/admin pages keep previous rendering path.
- `application.css` now contains a tokenized style block scoped to `.files-page`.

## Tests Added

- `spec/requests/files_spec.rb`
  - unauthenticated access redirect
  - default files list mockup rendering
  - selected state rendering
  - forbidden state rendering

## Tests Executed

- `bundle exec rspec spec/requests/files_spec.rb spec/requests/authentication_spec.rb spec/requests/invitations_spec.rb spec/requests/admin/invitations_spec.rb`

Result: `10 examples, 0 failures`.
