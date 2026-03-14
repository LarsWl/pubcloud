# Wireframe Decision: File Upload and Download UI

- Version: `mvp-v3`
- Date: 2026-03-14
- ADR: [2026-03-14-005](../../adr/2026-03-14-005-file-download-and-upload-mvc.md)

## Goal

Document the visual layout and interaction model for the file upload form page and the Download affordance on file cards, as shipped in the `feat(files): add file download and upload` commit.

## Constraints

- Must reuse the existing app shell (top bar + folder sidebar) for visual continuity
- Upload page is a separate route (`GET /files/new`) — not a modal
- Download is a direct link per file card (no confirmation step)
- No drag-and-drop in this iteration (MVP)

## Options Considered

### Option A — Upload in-page modal overlay (rejected)
Triggers a modal from the Upload button. Keeps user on the files page.
- **Pro:** fewer navigation hops
- **Con:** modal complexity out of scope for MVP; modal with file input has accessibility edge cases; no separate URL makes sharing/bookmarking impossible

### Option B — Dedicated upload form page, same shell (selected)
Navigate to `/files/new` which renders the full app shell with a centered upload panel.
- **Pro:** consistent shell; clean URL; standard Rails form flow; simple to implement and test
- **Con:** one extra navigation step vs modal

### Option C — Upload embedded inline at top of file grid (rejected)
Expand a form section at the top of the grid when Upload is clicked.
- **Pro:** zero navigation hops
- **Con:** layout shift disrupts scanning; harder to implement with Turbo without extra complexity

## Selected Design: Option B

### Desktop upload form (D-07 / D-08)
- Full app shell: top bar + sidebar + content panel
- Content panel shows a centered upload card (520px wide)
- Card contains: breadcrumb `Files / Upload`, `<h1>Upload a file</h1>`, file input, Upload + Cancel buttons
- Error state (D-08): red error banner above the file input listing validation messages

### File browser with Download (D-06)
- Per-card Download link rendered below the file metadata (size)
- Folder cards omit the Download link
- Link style: accent blue, small weight, `↓ Download` label

### Mobile upload form (M-04)
- Top bar shows `Files / Upload` breadcrumb
- Upload card fills the screen width with same field/button layout

## Visual Artifacts

- [desktop-files-with-download.svg](./svg-mvp-v1/desktop-files-with-download.svg) — D-06
- [desktop-upload-form.svg](./svg-mvp-v1/desktop-upload-form.svg) — D-07
- [desktop-upload-form-error.svg](./svg-mvp-v1/desktop-upload-form-error.svg) — D-08
- [mobile-upload-form.svg](./svg-mvp-v1/mobile-upload-form.svg) — M-04
- [wireframes-latest-upload.svg](./wireframes-latest-upload.svg) — composite overview

## Open Questions

- Drag-and-drop file area: deferred to a future iteration
- Upload progress indicator: deferred (large files); consider Turbo Stream update in v4
- Download for folders (zip): out of scope for MVP
