# MVP File Browser Component Specs

- ADR link: [2026-03-14-003](../../adr/2026-03-14-003-mvp-file-browser-visual-and-navigation-architecture.md)
- Scope: behavior contract for implementation in ERB partials + Stimulus controllers, with Lookbook-ready state definitions.

## SVG Artifact

- [mvp-file-browser-components.svg](./mvp-file-browser-components.svg)

## `AppTopBar`

- Purpose: global section navigation and session-level actions.
- Variants: desktop full nav, tablet compact nav, mobile compact header.
- States: default, active section, keyboard focus, scrolled shadow.
- Accessibility notes: expose `nav` landmark and `aria-current="page"` on active section link.
- Content constraints: max 4 global sections for MVP (`Dashboard`, `Files`, `Shared`, `Admin`), overflow via menu if extended.
- Related preview path: `lookbook/navigation/app_top_bar/*`.

## `FolderSidebarTree`

- Purpose: in-filesystem hierarchical navigation.
- Variants: persistent desktop sidebar, collapsible tablet panel, mobile drawer content.
- States: default, hover, expanded node, collapsed node, selected folder, loading children, forbidden node.
- Accessibility notes: use tree semantics (`role="tree"`, `role="treeitem"`), support keyboard expand/collapse.
- Content constraints: show at most 3 nesting levels by default, lazy-load deeper nodes.
- Related preview path: `lookbook/navigation/folder_sidebar_tree/*`.

### Tree Item Visual States

| State | Background | Text color | Font weight | Condition |
|---|---|---|---|---|
| Default | transparent | `--color-text-primary` | regular | base state |
| Hover | `--color-surface-muted` | `--color-text-primary` | regular | `:hover` + not active + not forbidden |
| Active / Selected | `--color-accent-soft` | `--color-text-primary` | semibold | `.is-active` class |
| Forbidden | `#fee2e2` | `--color-feedback-danger` | semibold | `.is-forbidden` class |

### Link normalization (mandatory)

`<a>` elements with `.files-tree-item` must set `color: var(--color-text-primary)` and `text-decoration: none` to prevent browser UA link styles from overriding the design.

### Hover transition

Use `transition: background-color var(--motion-fast) var(--ease-standard)` (120ms). Do not animate color or font-weight.

### Stimulus controller — `folder-tree`

- Attached to `.files-tree` (`data-controller="folder-tree"`).
- Each `<li>` uses `data-action="mouseenter->folder-tree#hoverOn mouseleave->folder-tree#hoverOff"`.
- `hoverOn`: adds `.is-hovered` to the `<li>` element for JS-driven extended effects.
- `hoverOff`: removes `.is-hovered`.
- Stub: `handleKeydown` wired to `keydown@window` — no-op for now; structure ready for arrow-key tree navigation in a future iteration.
- CSS remains the visual source of truth; Stimulus enriches the interaction layer.

## `BreadcrumbPath`

- Purpose: show current folder context and enable upward jumps.
- Variants: full desktop breadcrumb, truncated mobile breadcrumb with overflow menu.
- States: default, hover, focus, long-path overflow.
- Accessibility notes: announce as breadcrumb navigation with ordered links.
- Content constraints: each segment max 24 chars before truncation with tooltip/title.
- Related preview path: `lookbook/navigation/breadcrumb_path/*`.

## `FileGrid`

- Purpose: render mixed folder/file content in primary browsing area.
- Variants: default grid (MVP), compact grid (optional toggle if needed later).
- States: loading skeleton, loaded, empty, error retry.
- Accessibility notes: preserve logical tab order and visible focus outline on file cards.
- Content constraints: default card width 180-220px desktop; min 140px on mobile.
- Related preview path: `lookbook/files/file_grid/*`.

## `FileCard`

- Purpose: represent one file or folder with key metadata and quick actions.
- Variants: folder card, file card, selected card.
- States: default, hover, selected, focused, disabled (forbidden), action-menu open.
- Accessibility notes: card primary action must be keyboard-invokable with Enter/Space.
- Content constraints: show filename, type icon, modified timestamp; optional size for files only.
- Related preview path: `lookbook/files/file_card/*`.

## `SelectionActionBar`

- Purpose: show bulk actions when multiple items are selected.
- Variants: hidden, sticky bottom desktop, sticky top mobile.
- States: inactive, active with count, destructive action confirm pending.
- Accessibility notes: announce selection count changes via polite live region.
- Content constraints: max 3 primary actions in MVP (`download`, `move`, `remove`); extra actions in overflow.
- Related preview path: `lookbook/files/selection_action_bar/*`.

## `MobileBottomTabs`

- Purpose: global navigation on mobile.
- Variants: icon + label tab, badge tab (optional shared count).
- States: default, active, focus, disabled.
- Accessibility notes: minimum tap target 44x44 and visible active state not based on color alone.
- Content constraints: max 4 tabs in MVP.
- Related preview path: `lookbook/navigation/mobile_bottom_tabs/*`.

## `FolderDrawer`

- Purpose: mobile/tablet entry point for folder tree.
- Variants: partial-height sheet, full-height sheet for deep hierarchy.
- States: closed, opening, open, closing.
- Accessibility notes: focus trap while open; close on Escape and backdrop tap.
- Content constraints: header includes current root and explicit close action.
- Related preview path: `lookbook/navigation/folder_drawer/*`.

## `StatePanel`

- Purpose: standardized rendering for empty, error, and forbidden states.
- Variants: `empty`, `error`, `forbidden`.
- States: default, action-focused.
- Accessibility notes: include clear heading and plain-language message for screen readers.
- Content constraints: single primary action and optional secondary action.
- Related preview path: `lookbook/feedback/state_panel/*`.

## Edge Cases To Cover In Lookbook

- Long file names with extension preservation.
- Folder tree with mixed permissions in siblings.
- Deep breadcrumb path on small mobile width.
- Grid with mixed media types and missing thumbnails.
- Network loss during folder switch and safe retry.
