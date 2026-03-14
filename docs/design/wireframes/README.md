# Wireframes

Store SVG wireframe artifacts and planning docs:

- frame inventory
- exported/import-ready SVG snapshots for review

Recommended sections per file:

- goal
- desktop frames
- mobile frames
- state coverage (empty/loading/error/forbidden)
- linked SVG wireframe artifacts

## Packaging Standard

- Keep root-level latest files: `wireframes-latest.md` and `wireframes-latest-*.svg`.
- For each wireframe decision, store a `.md` description and import-ready `.svg` screens.
- SVG compatibility baseline is import-ready `.svg` files committed in repository.

## Current Artifacts

### Latest package (mvp-v3)
- [wireframes-latest.md](./wireframes-latest.md) — latest accepted wireframe package description
- [wireframes-latest-desktop.svg](./wireframes-latest-desktop.svg) — D-06: file browser with Download links
- [wireframes-latest-mobile.svg](./wireframes-latest-mobile.svg) — mobile file browser baseline
- [wireframes-latest-upload.svg](./wireframes-latest-upload.svg) — upload form composite (D-07 · D-08 · M-04)
- [wireframes-latest-signin.svg](./wireframes-latest-signin.svg) — sign-in page composite overview

### Decision packages
- [file-upload-download.md](./file-upload-download.md) — upload form and Download link decision (mvp-v3)
- [sign-in-page.md](./sign-in-page.md) — sign-in page layout decision (mvp-v2)
- [mvp-file-browser-wireframes.md](./mvp-file-browser-wireframes.md) — file browser frame inventory (mvp-v1)

### Sign-in page frames
- [sign-in-wireframe-desktop.svg](./sign-in-wireframe-desktop.svg) — desktop full frame
- [sign-in-wireframe-mobile.svg](./sign-in-wireframe-mobile.svg) — mobile full frame
- [sign-in-wireframe-states.svg](./sign-in-wireframe-states.svg) — page states board

### Full SVG import package
- [svg-mvp-v1/README.md](./svg-mvp-v1/README.md) — D-01…D-08 + M-01…M-04 import-ready screens
