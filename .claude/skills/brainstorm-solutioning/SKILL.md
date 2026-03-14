---
name: brainstorm-solutioning
description: Facilitate structured brainstorming to explore and compare multiple solution options for a problem, then converge on a rational decision. Use when the user wants to discuss alternatives, evaluate trade-offs, de-risk approach selection, or align on implementation direction before execution.
---

# Brainstorm Solutioning

Run a guided brainstorm that turns ambiguity into a decision.
Always produce a clear decision summary and then document decisions via `project-documentation`.

## Session Workflow

### 1) Frame the Problem

- Define problem statement in one sentence.
- Capture goals, constraints, and success criteria.
- Separate facts, assumptions, and open questions.

### 2) Generate Options

- Generate at least 3 distinct solution options.
- Include one conservative option and one bold option.
- Keep options implementation-ready, not abstract slogans.

### 3) Evaluate Trade-offs

Evaluate each option against:
- implementation complexity
- delivery speed
- cost
- operational risk
- scalability/performance
- maintainability
- team fit and skill availability

Use explicit pros/cons and call out key uncertainties.

### 4) Converge on a Decision

- Select recommended option and explain why it wins now.
- Record rejected options and rejection rationale.
- Define guardrails and rollback/fallback path.
- Define next actionable steps.

## Output Format

Return brainstorm results in this structure:
1. Problem framing
2. Options considered
3. Trade-off matrix summary
4. Recommended decision
5. Risks and mitigations
6. Next steps

## Mandatory Documentation Step

After each completed brainstorm:
- Invoke skill `project-documentation` at:
  `/Users/egor/pubcloud/skills/project-documentation`
- Create or update decision documentation and ADR files for accepted decisions.
- Add UML documentation only when decision changes architecture, flow, or component boundaries.

## Facilitation Rules

- Stay neutral while exploring; become decisive at convergence.
- Prefer clarity and explicit trade-offs over generic advice.
- If critical data is missing, state assumptions and proceed with best effort.
- Never end with "it depends" without a recommendation.

## Completion Criteria

The session is complete only if:
1. Multiple options were explored and compared.
2. A final recommendation was provided.
3. Decision documentation was created or updated through `project-documentation`.
