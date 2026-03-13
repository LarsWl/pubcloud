# MVP File Browser Wireframe Plan

- ADR link: [2026-03-14-003](../../adr/2026-03-14-003-mvp-file-browser-visual-and-navigation-architecture.md)
- Goal: define minimum frame set for implementation in ERB + Hotwire without visual ambiguity.
- SVG package: [svg-mvp-v1/README.md](./svg-mvp-v1/README.md)

## Desktop Frames

| Frame ID | Name | Purpose | Required Regions |
| --- | --- | --- | --- |
| D-01 | App shell baseline | Validate structural layout | Top app bar, left sidebar tree, content header, file grid |
| D-02 | Folder depth level 2+ | Verify breadcrumbs and hierarchy | Breadcrumbs, folder title, grid of mixed files/folders |
| D-03 | File selected | Define preview and quick actions | File card selected state, action row (download/share/details) |
| D-04 | Multi-select mode | Confirm bulk action UX | Selection counter, sticky bulk action bar |
| D-05 | Permission denied | Make boundaries explicit | Forbidden panel in content area, safe back navigation |

## Mobile Frames

| Frame ID | Name | Purpose | Required Regions |
| --- | --- | --- | --- |
| M-01 | Files tab baseline | Core mobile layout | Top bar, compact breadcrumb line, file grid, bottom tabs |
| M-02 | Folder drawer open | Folder tree access pattern | Slide-over drawer, nested tree items, close gesture |
| M-03 | File actions | Primary action access | Action sheet with download/share/details |
| M-04 | Empty folder | Clarify no-content guidance | Empty illustration block, upload/create folder CTA |
| M-05 | Error state | Recovery behavior | Inline error banner, retry action |

## Mandatory State Coverage

- Loading: skeleton for breadcrumbs, sidebar tree, and first grid row.
- Empty: no files/folders in current directory with clear next step.
- Error: failed content load with retry and support hint.
- Forbidden: unauthorized folder/file state with non-destructive exit.
- Offline degraded mode (mobile): keep last loaded list visible with warning banner.

## Responsive Rules

- Desktop breakpoint: show persistent left tree from `>= 1024px`.
- Tablet breakpoint: allow collapsible left tree between `768px` and `1023px`.
- Mobile breakpoint: hide persistent tree and expose folder drawer trigger under `768px`.
- Top app bar remains global and fixed; bottom tabs appear only on mobile.

## Handoff Notes

- Use frame IDs in PR descriptions to bind implementation to design intent.
- Keep all spacing and size decisions mapped to `docs/design/tokens/mvp-file-browser-tokens.md`.

## Concrete Wireframe Files

| Frame ID | Importable File |
| --- | --- |
| D-01 | [svg-mvp-v1/desktop-files-default.svg](./svg-mvp-v1/desktop-files-default.svg) |
| D-03 | [svg-mvp-v1/desktop-files-selected.svg](./svg-mvp-v1/desktop-files-selected.svg) |
| D-05 | [svg-mvp-v1/desktop-files-forbidden.svg](./svg-mvp-v1/desktop-files-forbidden.svg) |
| M-01 | [svg-mvp-v1/mobile-files-default.svg](./svg-mvp-v1/mobile-files-default.svg) |
| M-02 | [svg-mvp-v1/mobile-folder-drawer.svg](./svg-mvp-v1/mobile-folder-drawer.svg) |
| M-03 | [svg-mvp-v1/mobile-file-actions.svg](./svg-mvp-v1/mobile-file-actions.svg) |
