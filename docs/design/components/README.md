# Components

Store component-level UX specs aligned with Lookbook examples.

Document for each component:

- purpose
- variants
- states (default, hover, focus, disabled, error)
- accessibility notes
- content/data constraints
- related Lookbook preview path
- SVG state artifacts for key variants

## Packaging Standard

- Keep root-level latest files: `components-latest.md` and `components-latest-*.svg`.
- For each component decision, store a `.md` behavior description and one or more `.svg` state artifacts.
- Do not merge new component decisions without paired SVG visual states.

## Current Artifacts

- [components-latest.md](./components-latest.md) - latest accepted component package description
- [components-latest-states.svg](./components-latest-states.svg) - file browser component state board
- [sign-in-form-states.svg](./sign-in-form-states.svg) - sign-in form input and button states
- [mvp-file-browser-components.md](./mvp-file-browser-components.md) - behavior and state specs for MVP navigation and file browsing components
- [mvp-file-browser-components.svg](./mvp-file-browser-components.svg) - SVG artifact for MVP component decision
- [sign-in-form-component.md](./sign-in-form-component.md) - behavior spec for sign-in form component
