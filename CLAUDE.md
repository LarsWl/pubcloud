# Project Guide

This repository contains a personal self-hosted cloud project.
This file is a high-level guide only.
Detailed decisions and implementation records live in project documentation indexes.

## Project Overview

### Purpose
Build a secure and usable personal cloud for private and family file workflows.

### Audience
- primary owner
- invited family members and close trusted users

### Why This Project Exists
- keep personal/family data under owner control
- provide convenient access to files and media over the internet
- balance privacy, simplicity, and maintainability for a small team/project

## Technology Stack

- Backend: `Ruby on Rails`
- Frontend: `ERB + Hotwire + Stimulus`
- Database: `PostgreSQL`
- Auth: `Devise`
- Authorization: policy-based app-layer authorization
- Storage: Rails-managed file storage
- Media server: `Jellyfin`
- Runtime/packaging: Dockerized Rails app
- Testing: `RSpec`

## Documentation Source Of Truth

Use documentation indexes instead of duplicating detailed decisions in this file:

- Architecture Decision Records index: `docs/adr/README.md`
- UML diagrams index: `docs/uml/README.md`
- Implementation notes index: `docs/implementation/README.md`
- Design documentation index: `docs/design/README.md`

If this file and ADRs diverge, ADR documentation is the source of truth.

## Development Standards (Mandatory)

These rules are required for every meaningful code change.

### 1) Tests Are Mandatory

- Every behavior change must be covered by automated tests.
- Bug fixes must include a regression test.
- Security- or storage-sensitive changes must have explicit coverage.
- Authorization boundaries must be tested explicitly.

### 2) Running Tests Is Mandatory

- Always run relevant test suites before considering work complete.
- Include executed test commands in the change summary.
- If a test cannot be run, state that clearly with the reason and risk.

### 3) Documentation Is Mandatory

- Always update documentation for non-trivial changes.
- Always use the `project-documentation` skill when preparing decision/implementation documentation.
- For UI/UX and navigation decisions, create/update design artifacts in `docs/design/` and update `docs/design/README.md`.
- For architecture or major technical direction changes:
  - create/update ADRs in `docs/adr/`
  - update `docs/adr/README.md`
- Update UML and implementation docs when behavior/structure materially changes.

## Skill Participation (Mandatory)

- Always involve `professional-ui-ux-design` when making or changing design decisions (visual direction, navigation, wireframes, tokens, component UX behavior).
- Always involve `senior-fullstack-ruby-on-rails` when implementing, refactoring, or testing application code.

## Engineering Principles

- Prefer small, reversible, value-first iterations.
- Keep controllers thin and move workflow logic to services.
- Keep authorization explicit and centralized in the application layer.
- Prefer clear naming and predictable boundaries over clever abstractions.
- Avoid speculative infrastructure and premature optimization.
- Prioritize data privacy and integrity over feature breadth.

## Iterative Delivery Workflow

1. Restate requirement and acceptance criteria.
2. Check ADR/documentation context.
3. Implement the smallest useful vertical slice.
4. Add/update automated tests.
5. Run relevant tests.
6. Update documentation using `project-documentation` skill.
7. Summarize changes, risks, and follow-ups.
