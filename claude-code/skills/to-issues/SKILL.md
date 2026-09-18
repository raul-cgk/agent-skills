---
name: "to-issues"
description: "Use when a bounded request, sufficiently shaped plan or specification, conversation, or existing issue set needs to become one or more self-contained implementation issues, with optional tracker publication. Do not use for product discovery, unresolved design, queue triage, implementation, review, or general issue administration."
argument-hint: "<bounded request, plan, specification, conversation, or issue set>"
model: "opus"
effort: "high"
---

# To Issues

Turn sufficiently shaped work into the fewest implementation issues that another implementer can understand and complete from the issue and referenced repository context.

## 1. Understand the source

- Read the request and any referenced conversation, specification, issue bodies, and material comments.
- Read repository rules and the applicable issue template. Inspect only the code, history, consumers, or tracker state needed to avoid authoring fiction.
- Establish the problem or outcome, evidence, settled decisions, material constraints, exclusions, and expected observation of success.
- Separate verified facts and owner decisions from assumptions. Link discoverable context instead of copying it into every issue.

## 2. Check whether issues can be shaped

- Resolve cheap factual gaps that materially affect issue content or decomposition.
- Stop when an unresolved product, external-contract, architectural, or proposal-level decision could change the outcome, boundaries, issue set, dependencies, or acceptance criteria.
- When stopping, state the unresolved decision, why its alternatives change the issues, the cheapest evidence or owner choice needed, and any proposed material that remains stable.
- Do not replace unresolved discovery or design with speculative issues. Point to the repository's specification, ADR, RFC, or ordinary planning mechanism when one exists.

## 3. Shape the fewest coherent issues

- Keep one issue when one coherent, landable change can deliver and verify the outcome.
- Otherwise prefer end-to-end capability slices: each issue should make a meaningful behavior independently demonstrable and leave the system working.
- Do not split by architectural layer merely because layers exist. A separate enabling issue is justified only when it independently creates safety, proof, compatibility, or a necessary seam for later work.
- For a wide incompatible change that cannot land safely as capability slices, use expand, migrate, and contract: add the new form compatibly, migrate consumers in independently safe batches, then remove the old form after every migration. Make the final removal explicit.
- Keep related tests or proof with the behavior they grade unless a separately landable test or harness change is genuinely useful.
- Preserve implementation discretion. Include a mechanism, path, or code shape only when it is a settled constraint or communicates a decision more precisely than prose.

## 4. Express the right evidence

- For a feature or behavior change, capture the problem or outcome, material context and constraints, acceptance criteria, and credible proof.
- For a defect, preserve reproduction evidence, actual behavior, expected behavior, affected environment or conditions, and the observation that will prove the fix.
- For a migration, preserve compatibility invariants, affected consumers, phase completion conditions, and the final removal condition.
- Ensure each acceptance criterion belongs to that issue, can distinguish the desired result from the starting state, and has a credible observation or test.
- Write so an implementer who missed the preceding conversation can identify the outcome, material constraints, and completion evidence by reading the issue and its references. Leave ordinary implementation choices open.

## 5. Wire only real relationships

- Use parent and sub-issue relationships for hierarchy, blocked-by only for genuine prerequisites, and related links for relevant non-blocking work.
- Treat shared mutable surfaces as a scheduling concern, not an issue dependency.
- Keep dependencies necessary and acyclic. Create no routine review, QA, CI, landing, or recovery issues.

## 6. Draft or publish

- Return issue drafts when publication was not requested.
- Before publishing, search the target scope for obvious duplicates and surface an existing issue instead of silently duplicating it.
- When publication was explicitly requested, follow the target template, create prerequisites before dependents, use native relationships when supported, and apply metadata only when requested or unambiguous.
- Do not modify or close source or parent issues unless explicitly requested.
- Read back every created issue, requested metadata value, and relationship. If a later operation fails, preserve successful URLs and report the exact partial state and recovery action.

## Issue shape

Use the repository's required template first. Otherwise choose only the sections the issue needs:

```text
Title: <observable outcome or concrete problem>

## Outcome                         # feature or change
<what becomes true and why it matters>

## Reproduction                    # defect
<conditions and steps>
Actual: <observed behavior>
Expected: <required behavior>

## Acceptance criteria
- <observable condition>

## Context and constraints
<only durable decisions, invariants, boundaries, or exclusions needed for implementation>

## Proof
<credible observation or test>

## Dependencies
<true blockers only; prefer tracker relationships>
```

Omit empty or redundant sections. The issue is a durable implementation handoff, not a transcript, exhaustive specification, readiness certificate, or implementation recipe.
