# MVP File Browser Tokens

- ADR link: [2026-03-14-003](../../adr/2026-03-14-003-mvp-file-browser-visual-and-navigation-architecture.md)
- Scope: semantic tokens for MVP file browsing surfaces, navigation, and interactive states.

## SVG Artifact

- [mvp-file-browser-tokens.svg](./mvp-file-browser-tokens.svg)

## Color Tokens

| Token | Value | Usage Guidance | Component Examples |
| --- | --- | --- | --- |
| `--color-surface-app` | `#f5f7fb` | Global page background | App shell |
| `--color-surface-panel` | `#ffffff` | Elevated content and cards | Sidebar, file card, drawer |
| `--color-surface-muted` | `#eef2f8` | Secondary surfaces | Breadcrumb strip, hover rows |
| `--color-border-default` | `#d8e0ec` | Default separators and outlines | Card border, sidebar dividers |
| `--color-border-strong` | `#b9c6da` | Focused or active structural edges | Selected folder item |
| `--color-text-primary` | `#1f2937` | Primary readable text | Headings, filenames |
| `--color-text-secondary` | `#52607a` | Supporting metadata | File size, modified date |
| `--color-text-inverse` | `#ffffff` | Text on strong accents | Primary action buttons |
| `--color-accent-primary` | `#2563eb` | Action and focus color | Links, active tabs, selected card border |
| `--color-accent-soft` | `#dbeafe` | Accent background tint | Active breadcrumb, selected tree row |
| `--color-feedback-success` | `#15803d` | Positive confirmation | Upload success toast |
| `--color-feedback-warning` | `#b45309` | Caution state | Storage warning |
| `--color-feedback-danger` | `#b91c1c` | Destructive and forbidden state | Delete affordance, forbidden panel |

## Typography Tokens

| Token | Value | Usage Guidance | Component Examples |
| --- | --- | --- | --- |
| `--font-family-base` | `"Nunito", "Noto Sans", sans-serif` | App default text stack | All text |
| `--font-size-xs` | `12px` | Metadata and helper text | File meta, hints |
| `--font-size-sm` | `14px` | Dense controls | Breadcrumbs, tree rows |
| `--font-size-md` | `16px` | Body text baseline | File names, menu items |
| `--font-size-lg` | `20px` | Section headings | Folder title |
| `--font-weight-regular` | `400` | Body copy | Default text |
| `--font-weight-medium` | `500` | Emphasis without heavy contrast | Table headers, selected row |
| `--font-weight-semibold` | `600` | Priority labels | Page title, active tab |
| `--line-height-tight` | `1.25` | Compact headings | Titles |
| `--line-height-regular` | `1.5` | Body readability | Metadata blocks |

## Spacing, Radius, and Elevation Tokens

| Token | Value | Usage Guidance | Component Examples |
| --- | --- | --- | --- |
| `--space-1` | `4px` | Micro spacing | Icon to label gap |
| `--space-2` | `8px` | Tight control padding | Breadcrumb chip padding |
| `--space-3` | `12px` | Standard component inner spacing | Tree item padding |
| `--space-4` | `16px` | Default section spacing | Card padding |
| `--space-5` | `24px` | Large region spacing | Content header to grid |
| `--space-6` | `32px` | Desktop layout spacing | Shell gutters |
| `--radius-sm` | `6px` | Small controls | Buttons, tags |
| `--radius-md` | `10px` | Cards and panels | File card, sidebar blocks |
| `--radius-lg` | `14px` | Overlays | Mobile drawer, action sheet |
| `--shadow-sm` | `0 1px 2px rgba(17, 24, 39, 0.08)` | Subtle panel lift | Sidebar |
| `--shadow-md` | `0 6px 20px rgba(17, 24, 39, 0.12)` | Overlay prominence | Drawer, action sheet |

## Motion Tokens

| Token | Value | Usage Guidance | Component Examples |
| --- | --- | --- | --- |
| `--motion-fast` | `120ms` | Minor feedback | Hover/focus transitions |
| `--motion-base` | `180ms` | Standard transition | Folder drawer open/close |
| `--motion-slow` | `260ms` | Larger layout transition | Sidebar collapse |
| `--ease-standard` | `cubic-bezier(0.2, 0, 0, 1)` | Primary easing | Most transitions |
| `--ease-emphasized` | `cubic-bezier(0.2, 0.8, 0.2, 1)` | Entering overlays | Action sheet enter |

## Usage Rules

- Keep text/background contrast at WCAG AA minimum for all core navigation and file labels.
- Accent colors indicate focus and actions; never use accent alone to convey permission state.
- Component spacing must use `--space-*` tokens only (no hardcoded one-off values in templates).
- Mobile tap targets must be at least `44px` high including padding tokens.
