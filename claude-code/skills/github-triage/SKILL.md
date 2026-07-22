---
name: "github-triage"
description: "Read-only routing of arbitrary GitHub issues, pull requests, filters, or queues. Use to identify work whose present execution basis is ready, needs agent-resolvable contract construction, requires owner input, or should be deferred."
argument-hint: "<issues-prs-repo-or-filter>"
model: "sonnet"
effort: "medium"
---

# GitHub Triage

- Use explicit issues, pull requests, filters, or repositories when supplied.
- For direct invocation without explicit scope, use the current GitHub repository.
- Require an explicit request before broadening across repositories.
- Treat labels, assignment, milestones, and project status as signals, never readiness proof.
- Judge the semantic evidence present, not its headings, authoring method, labels, IDs, or provenance.
- Remain read-only: do not comment, label, assign, close, merge, patch, change project state, or spawn agents.
- Stop after routing. Do not construct Work Contracts, implement work, perform the final code review, or decide landing.

## Triage loop

### Scope

- Resolve scope in this order: explicit items or filters → explicit repositories → current repository.
- Never broaden silently.
- Inventory the requested scope before selecting items for deeper inspection.
- Inspect every item when feasible; otherwise inspect the slice most likely to change routing.
- Report exact coverage and anything skipped.

### Understand

- Read repository rules and the product or architecture sources they identify.
- Read each surfaced item's body, material comments, and current GitHub state.
- Inspect code, diff, CI, tests, history, or dependency evidence only as far as needed for a reliable route.
- State the observable desired outcome, user or repository impact, owning surface, important dependencies, and intended next operation.
- Separate issue or PR claims from evidence you verified.
- Name material risk from blast radius, reversibility, contracts, data, security, concurrency, lifecycle, or compatibility.
- Classify risk:
  - `LOW` — localized, reversible, no contract, data, security, or concurrency boundary.
  - `MEDIUM` — multiple callers or meaningful failure-path or operability risk.
  - `HIGH` — contract, data, migration, concurrency, lifecycle, compatibility, or broad blast radius.
  - `CRITICAL` — security boundary, irreversible data or infrastructure, or production-wide blast radius.
- Stop before autoreview-level analysis unless correctness determines whether the item is actionable at all.

### Judge the execution basis

Route an item as ready only when all hold:

- **Outcome:** the next action and observable completion condition are clear.
- **Decision completeness:** a worker need not choose product or contract behavior.
- **Boundaries:** ownership, consumers, dependencies, and material preservation requirements are identifiable and bounded.
- **Authority:** an explicit caller instruction or repository rule authorizes the next action.
- **Proof plan:** acceptance criteria have a credible verification path and QA applicability is known.
- **Risk:** material failure surfaces are known well enough to name review lenses.

- Accept any source form that satisfies these semantics. Do not require a Program Contract, Work Contract marker, generated metadata, or prior invocation of another skill.
- Confirm a complete current basis without repeating settled contract construction. Investigate only missing, stale, or contradictory evidence that could change the route.
- Without repository delegation rules, treat only reversible, behavior-preserving, verifiable work as ready. Route user-visible, contract, data, security, infrastructure, or irreversible changes without authority to the owner.

### Route

- `READY` — the present execution basis supports `IMPLEMENT`, `REVIEW`, `FIX`, or `PROVE` under identified existing authority.
- `NEEDS_CONTRACT` — agent-resolvable grounding, decision evidence, boundaries, contract construction, or decomposition is missing or stale.
- `OWNER` — needs product or contract choice, owner-only access, irreversible authority, or an explicit waiver.
- `DEFER` — stale, duplicate, superseded, invalid, out of scope, or not worth acting on.

- Resolve evidence available through a cheap read-only check before using `NEEDS_CONTRACT`. Route there when completing the execution basis requires dedicated research, prototyping, or decomposition.
- Use `NEEDS_CONTRACT` when `FIX` or `PROVE` lacks an identifiable candidate SHA. A `REVIEW` without a candidate is issue-only analysis and cannot satisfy a landing gate.
- Use `OWNER` rather than `NEEDS_CONTRACT` when the missing basis requires judgment or authority an agent cannot supply.

Credential rule:

- Access required to understand or implement safely → `OWNER`.
- Access required only for final proof, with an exact owner-run proof path → `READY` with a proof dependency.
- No reliable proof path → `OWNER`.

## Output contract

Use URL-first items in this order. Omit empty sections.

```text
SCOPE
Repository/filter: <scope>
Coverage: <inspected n of m>
Skipped: <items or categories, with reason>

READY
<url> — <title>
Action: IMPLEMENT | REVIEW | FIX | PROVE
Outcome: <observable completion condition>
Impact: <why the item matters>
Basis: <verified evidence supporting readiness>
Authority basis: <caller instruction or repository rule>
Candidate: <SHA for FIX, REVIEW target, or PROVE; otherwise none>
Boundaries: <owning surfaces and dependencies>
Risk: <class and material review lenses>
Proof plan: <verification path and known proof dependency>

NEEDS_CONTRACT
<url> — <title>
Missing or stale: <execution-basis evidence, boundary, or decomposition>
Why material: <how it could change the next operation>
Next evidence: <specific contract-construction step>

OWNER
<url> — <title>
Decision/access: <single required choice, credential, or authority>
Why owner: <why an agent cannot resolve it safely>

DEFER
<url> — <title>
Reason: <stale, duplicate, superseded, invalid, or out of scope>
```

- Route code execution to the orchestrator; do not prescribe worker count or reviewer topology.
- A `READY` item supplies its execution basis directly; downstream consumers must not require methodology-specific provenance.
- Do not include type, size, priority, author trust, or lifecycle fields unless the caller explicitly needs them.
