# UML Documentation Format

Use this guide to produce consistent UML documentation from written code.

## Output Location

- Store UML in `docs/uml/`.
- Use one file per diagram.
- Prefer descriptive names:
  - `class-domain-model.puml`
  - `sequence-checkout-flow.puml`
  - `component-backend-services.puml`

## Preferred Notation

1. Use PlantUML (`.puml`) by default.
2. Keep Mermaid only if the repository already uses Mermaid.

## Diagram Selection

- Class diagram: static structure of entities/services/value objects.
- Sequence diagram: runtime interactions for key use-cases.
- Component diagram: module/service boundaries and dependencies.
- Package diagram: layered architecture or bounded contexts.
- Deployment diagram: runtime topology when infrastructure is relevant.

## Minimal Quality Bar

- Reflect actual code modules/classes/functions.
- Include only high-signal relations.
- Keep labels concrete (HTTP endpoints, queue topics, DB names, package names).
- Ensure diagram text is parsable by the chosen syntax.

## Suggested Header in Each Diagram File

```text
Scope: <what is covered and what is intentionally excluded>
Source: <folders/files used to infer this diagram>
```
