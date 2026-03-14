# 2026-03-14-005 — Activate importmap-rails + stimulus-rails JS pipeline

**Status:** Decided
**Date:** 2026-03-14

---

## Issue

`importmap-rails` and `stimulus-rails` were present in the `Gemfile` but never wired up.
No `config/importmap.rb`, no `app/javascript/application.js`, no `javascript_importmap_tags` in the layout.
Stimulus controllers could not load or connect to the DOM.

The first real Stimulus controller (`folder-tree`) was required to deliver JS-driven hover
interaction on the `FolderSidebarTree`. Without pipeline activation, the controller would be
inert and the feature would silently not work.

---

## Decision

Activate the importmap + stimulus-rails pipeline using the standard Rails 8 convention:

- `config/importmap.rb` — pins `@hotwired/turbo-rails`, `@hotwired/stimulus`,
  `@hotwired/stimulus-loading`, and all controllers via `pin_all_from "app/javascript/controllers"`.
- `app/javascript/application.js` — entry point; imports turbo-rails and the controller index.
- `app/javascript/controllers/application.js` — starts the Stimulus `Application` instance.
- `app/javascript/controllers/index.js` — eagerly loads all controllers from the `controllers/`
  directory using `eagerLoadControllersFrom`.
- `app/assets/config/manifest.js` — adds `//= link_tree ../../javascript .js` so Sprockets
  exposes all JS files for the importmap tag helper.
- `app/views/layouts/application.html.erb` — adds `<%= javascript_importmap_tags %>` to `<head>`.

Controller naming follows the feature-oriented convention from ADR 2026-03-14-002:
flat `controllers/` for now (tree is shallow), with `shared/` and feature-module subdirectories
when multiple controllers per feature emerge.

---

## Assumptions

- All controller JS files live under `app/javascript/controllers/` and are auto-discovered via
  `pin_all_from` + `eagerLoadControllersFrom`.
- No Node.js build step — importmap resolves ESM modules directly in the browser.
- Turbo is loaded through the same entry point; no separate Turbo bootstrap needed.
- Adding a new controller requires only creating the file; no index registration step.

---

## Constraints

- Must not introduce a build step (esbuild, webpack) — importmap is the project's chosen
  no-build JS path per ADR 2026-03-14-001.
- Controllers must remain focused on browser-side interaction; domain logic stays in Rails.
- Sprockets `manifest.js` must declare the JS tree so request specs (which render full HTML)
  do not raise `AssetNotPrecompiledError`.

---

## Positions

### Position 1 — importmap-rails eager-load (chosen)

Auto-discover controllers at page load. Zero registration boilerplate. Consistent with
stimulus-rails conventions.

**Pros:** no manual index; adding a file is sufficient; well-supported Rails 8 default.
**Cons:** eager-loads all controllers on every page; negligible at MVP scale.

### Position 2 — importmap-rails lazy-load per page

Load controllers on demand using `lazyLoadControllersFrom` with route-based hints.

**Pros:** smaller per-page payload.
**Cons:** requires route awareness in JS; adds complexity without measurable benefit at current scale.

### Position 3 — jsbundling-rails (esbuild/webpack)

Replace importmap with a build pipeline.

**Pros:** full npm ecosystem, tree-shaking, TypeScript.
**Cons:** adds Node dependency, build step, and operational overhead — contradicts the project's
low-complexity constraint for a small, trusted-user application.

---

## Argument

Position 1 matches the declared HTML-first, low-overhead direction. The pipeline is the
standard Rails 8 importmap bootstrap: familiar, low maintenance, and easily extended with
additional controllers by creating files. At MVP scale and team size, eager-loading all
controllers is a non-issue.

---

## Implications

- **`config/importmap.rb`** — new file; governs all JS pin declarations for the project.
- **`app/javascript/`** — new directory tree; all Stimulus controllers live under `controllers/`.
- **Layout** — `javascript_importmap_tags` now emitted on every page; Turbo and Stimulus active globally.
- **Sprockets manifest** — `//= link_tree ../../javascript .js` required for test-environment compatibility.
- **Controller convention** — follow `{feature}_controller.js` (flat) or
  `{feature}/{interaction}_controller.js` (scoped) per ADR 2026-03-14-002 when feature grows.
- **First controller** — `folder_tree_controller.js` manages `.is-hovered` on tree `<li>` elements
  and stubs `handleKeydown` for future keyboard nav.
- **Tests** — request specs render full HTML including `javascript_importmap_tags`; manifest fix
  keeps all 73 existing specs passing.

---

## Related Decisions

- [2026-03-14-001](./2026-03-14-001-html-first-interface-and-defer-rest-api-implementation.md) — HTML-first interface strategy (no-build JS is consistent)
- [2026-03-14-002](./2026-03-14-002-html-first-stimulus-structure-and-ui-endpoints-template.md) — Stimulus structure template (this ADR operationalises it)
- [2026-03-14-003](./2026-03-14-003-mvp-file-browser-visual-and-navigation-architecture.md) — MVP file browser visual direction (hover interaction delivered here)

---

## Related Requirements

- JS interaction layer required for `FolderSidebarTree` hover effects.
- No build step — importmap is the agreed low-overhead JS approach.
- Stimulus controller structure must be extensible for future interactive features.

---

## Related Artifacts

- `config/importmap.rb`
- `app/javascript/application.js`
- `app/javascript/controllers/application.js`
- `app/javascript/controllers/index.js`
- `app/javascript/controllers/folder_tree_controller.js`
- `app/views/layouts/application.html.erb`
- `app/assets/config/manifest.js`
- `docs/design/components/mvp-file-browser-components.md` (FolderSidebarTree hover spec)
- `docs/design/components/components-latest-states.svg` (updated state board)

---

## Notes

The `folder-tree` controller's `handleKeydown` method is a named stub. When keyboard tree
navigation is added, it should be filled in here without restructuring the controller file.
If the controller grows beyond hover + keyboard concerns, extract additional responsibilities
into a second scoped controller under a `files/` subdirectory per ADR 2026-03-14-002.
