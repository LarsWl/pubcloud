# Stimulus JS Pipeline Activation + FolderSidebarTree Hover

**Date:** 2026-03-14
**ADR:** [2026-03-14-005](../adr/2026-03-14-005-stimulus-js-pipeline-activation.md)
**Design:** [components/mvp-file-browser-components.md](../design/components/mvp-file-browser-components.md)

---

## What Was Delivered

### 1. JS pipeline bootstrap

`importmap-rails` + `stimulus-rails` gems were already in `Gemfile` but completely unwired.
This slice activates the full pipeline:

| File | Role |
|---|---|
| `config/importmap.rb` | Pin declarations for turbo-rails, stimulus, stimulus-loading, and all controllers |
| `app/javascript/application.js` | Entry point — imports turbo + controller index |
| `app/javascript/controllers/application.js` | Starts `Application.start()`, exports `application` |
| `app/javascript/controllers/index.js` | `eagerLoadControllersFrom("controllers", application)` |
| `app/views/layouts/application.html.erb` | Added `<%= javascript_importmap_tags %>` |
| `app/assets/config/manifest.js` | Added `//= link_tree ../../javascript .js` for Sprockets |

Turbo and Stimulus are now active on every page.

### 2. FolderSidebarTree CSS fix

`.files-tree-item` was applied to `<a>` tags but lacked link normalization, causing browser
default styling (blue/purple underline) to leak through.

Changes in `app/assets/stylesheets/application.css`:

- Added `color: var(--color-text-primary)`, `text-decoration: none`, `cursor: pointer`
- Fixed padding: `var(--space-2) var(--space-2)` → `var(--space-2) var(--space-3)` (matches token spec)
- Added `transition: background-color var(--motion-fast) var(--ease-standard)`
- Added hover rule: `.files-tree-item:hover:not(.is-active):not(.is-forbidden)` → `background: var(--color-surface-muted)`

Active and forbidden states are guarded by `:not()` — they do not change on hover.

### 3. `folder_tree_controller.js` — first Stimulus controller

`app/javascript/controllers/folder_tree_controller.js`:

- `hoverOn(event)` — adds `.is-hovered` to the `<li>` (`event.currentTarget`)
- `hoverOff(event)` — removes `.is-hovered`
- `handleKeydown(_event)` — stub; no-op; ready for future arrow-key tree nav

Wired in `app/views/files/index.html.erb`:
- `data-controller="folder-tree"` on both `<ul class="files-tree">` (sidebar + mobile drawer)
- `data-action="mouseenter->folder-tree#hoverOn mouseleave->folder-tree#hoverOff"` on each `<li>`

---

## Tests

All changes covered in `spec/requests/files_spec.rb`. 5 new examples added under "folder tree rendering":

1. Tree items render with `files-tree-item depth-0` class
2. Active folder receives `is-active` class
3. Child folder receives `depth-1` class when parent is open
4. Sidebar `<ul>` carries `data-controller="folder-tree"`
5. `<li>` items carry correct `data-action` wiring

Full suite: **73 examples, 0 failures**.

---

## Follow-ups

- Keyboard navigation (`handleKeydown`) — not implemented. Fill in when tree depth grows or
  accessibility requirement is formalised.
- `.is-hovered` CSS class — currently has no CSS rule beyond the `:hover` pseudo-class.
  Available for future JS-driven effects (e.g. ancestor path highlight) without changing the
  controller contract.
