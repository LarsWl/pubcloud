# Folder Creation Wireframes

- ADR link: [2026-03-17-001](../../adr/2026-03-17-001-folder-creation-form-design.md)
- Goal: define the minimum frame set for the folder creation form in ERB + Hotwire without visual ambiguity.
- Decision: Option A — full-page form mirroring the upload form layout.

## Frames

| Frame ID | Name | Purpose | Required Regions |
| --- | --- | --- | --- |
| FC-D-01 | Desktop folder creation form | Default state, root context | Top app bar, centered form panel, breadcrumbs, name input, action buttons |
| FC-D-02 | Desktop folder creation form — in subfolder | Context threading | Breadcrumbs showing parent, name input, Create / Cancel |
| FC-D-03 | Desktop folder creation form — validation error | Error feedback | Error banner, invalid name input, action buttons |
| FC-M-01 | Mobile folder creation form | Mobile layout | Top bar, form panel, name input, stacked buttons |

## Visual Artifacts

| Frame ID | File |
| --- | --- |
| FC-D-01, FC-D-02, FC-D-03 | [folder-creation-desktop.svg](./folder-creation-desktop.svg) |
| FC-M-01 | [folder-creation-mobile.svg](./folder-creation-mobile.svg) |

## Layout Decisions

### Desktop

- Reuses `.files-page` + `.files-top-bar` app shell (identical to upload form).
- Content region: centered panel `.files-upload-layout` > `.files-upload-panel` (reused CSS).
- Panel header: breadcrumbs (e.g. `Files / Photos / New folder`) + `<h1>New folder</h1>`.
- Form body: single `.files-upload-field` with text input for folder name.
- Actions: `Create folder` (primary button) + `Cancel` (muted button), row layout.

### Mobile

- Identical shell regions; panel expands to full width with `--space-4` horizontal padding.
- Buttons stack vertically: primary on top, muted below, full width.
- Minimum tap target: 44px height per design token rules.

## State Coverage

| State | Description |
| --- | --- |
| Default (root) | Breadcrumbs: `Files / New folder`; empty name input |
| Default (in folder) | Breadcrumbs: `Files / Photos / New folder`; empty name input |
| Validation error | Error banner above input; input border highlighted; name preserved |
| Success | Redirects to created folder contents (no wireframe needed) |

## Token Mapping

| Element | Token |
| --- | --- |
| Page background | `--color-surface-app` |
| Panel background | `--color-surface-panel` |
| Panel border | `--color-border-default` |
| Input border (default) | `--color-border-default` |
| Input border (focus) | `--color-accent-primary` |
| Error banner background | `#fee2e2` |
| Error text | `--color-feedback-danger` |
| Primary button bg | `--color-accent-primary` |
| Primary button text | `--color-text-inverse` |
| Muted button bg | `--color-surface-muted` |
| Muted button text | `--color-text-secondary` |
| Heading text | `--color-text-primary` |
| Label text | `--color-text-secondary` |
| Breadcrumb text | `--color-text-secondary` |

## Handoff Notes

- Frame IDs `FC-D-*` and `FC-M-*` should be referenced in PR descriptions.
- Reuse `.files-upload-layout`, `.files-upload-panel`, `.files-upload-header`, `.files-upload-field`,
  `.files-upload-actions`, `.files-button`, `.files-button-primary`, `.files-button-muted` CSS classes.
- No new CSS classes are required; the upload form CSS covers the folder creation form fully.
