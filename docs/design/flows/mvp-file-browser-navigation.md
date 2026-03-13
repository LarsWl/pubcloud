# MVP File Browser Navigation Flows

- ADR link: [2026-03-14-003](../../adr/2026-03-14-003-mvp-file-browser-visual-and-navigation-architecture.md)
- Scope: concrete navigation map for desktop and mobile MVP, including browse/open/share/download paths and guardrail states.

## SVG Artifact

- [mvp-file-browser-navigation.svg](./mvp-file-browser-navigation.svg)

## Global Navigation Map

```mermaid
flowchart LR
  Login["Login"] --> Dashboard["Dashboard"]
  Dashboard --> Files["Files"]
  Dashboard --> Shared["Shared"]
  Dashboard --> Admin["Admin"]
  Files --> Folder["Folder Context"]
  Shared --> Folder
  Folder --> Preview["File Preview"]
  Folder --> Upload["Upload"]
  Folder --> NewFolder["Create Folder"]
  Preview --> Download["Download"]
  Preview --> Share["Create Share Link"]
  Admin --> Invite["Invites and Access"]
```

## Desktop Browse Journey

```mermaid
flowchart TD
  A["Files Page (Top App Bar + Sidebar Tree + Grid)"] --> B["Select Folder in Sidebar Tree"]
  B --> C["Grid Refreshes for Current Folder"]
  C --> D["Open File Card"]
  D --> E["Preview Drawer or Page"]
  E --> F["Download Action"]
  E --> G["Create Share Link"]
  C --> H["Breadcrumb Click"]
  H --> C
  C --> I["Forbidden Folder"]
  I --> J["Show Permission State + Back Action"]
```

## Mobile Browse Journey

```mermaid
flowchart TD
  M1["Files Tab (Top Bar + Bottom Tabs + Grid)"] --> M2["Tap Folder Button"]
  M2 --> M3["Folder Drawer Opens"]
  M3 --> M4["Choose Folder"]
  M4 --> M5["Grid Updates"]
  M5 --> M6["Open File"]
  M6 --> M7["Open Action Sheet"]
  M7 --> M8["Download"]
  M7 --> M9["Create Share Link"]
  M5 --> M10["Empty State"]
  M5 --> M11["Network Error State"]
```

## Flow Guardrails

- Global app sections (`Dashboard`, `Files`, `Shared`, `Admin`) stay in top bar on desktop and bottom tabs on mobile.
- Folder tree controls only filesystem context and never replaces global section switching.
- Breadcrumbs always represent current folder path and provide upward navigation.
- Permission denial never silently hides context; show explicit forbidden state with safe return action.
