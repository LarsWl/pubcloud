# Tokens

Store design token specs with semantic naming.

Minimum groups:

- color tokens
- typography scale
- spacing scale
- radius/shadow/motion primitives

For each token include:

- name
- value
- usage guidance
- component examples
- SVG token artifacts (palette/scale boards)

## Packaging Standard

- Keep root-level latest files: `tokens-latest.md` and `tokens-latest-*.svg`.
- For each token decision, store a `.md` description and at least one `.svg` artifact.
- SVG artifacts must include color swatches, type scale, or spacing/radius/motion boards.

## Current Artifacts

- [tokens-latest.md](./tokens-latest.md) - latest accepted token package description
- [tokens-latest-palette.svg](./tokens-latest-palette.svg) - latest token palette and scale snapshot
- [mvp-file-browser-tokens.md](./mvp-file-browser-tokens.md) - semantic color/type/spacing/radius/shadow/motion tokens for MVP file browser
- [mvp-file-browser-tokens.svg](./mvp-file-browser-tokens.svg) - SVG artifact for MVP token decision
