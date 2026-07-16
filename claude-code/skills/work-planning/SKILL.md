---
name: "work-planning"
description: "Use when product or engineering work is too large or uncertain to decompose safely because unresolved decisions or evidence gaps could still change the approach, boundaries, sequencing, or proof."
argument-hint: "<large-or-uncertain-effort>"
model: "opus"
effort: "high"
---

# Work Planning

Turn loose or oversized work into a decision-complete `EXECUTION BRIEF` with candidate work that a fresh triage session can evaluate.

- Plan; do not implement production work.
- Treat the requested solution and current plan as hypotheses.
- Do not terminate applicable planning with only a decision, specification, research report, or issue list.

`FRAME -> SURFACE -> RESOLVE -> REVISE -> PACKAGE`

Repeat `RESOLVE -> REVISE` while a material decision or evidence gap remains.

## Result modes

Every invocation returns exactly one result. An optional persistent planning record carries state; it is not the user-visible result.

### Single action

Before entering the loop, inspect enough evidence to test whether planning is unnecessary.

Use this non-applicability exit only when the work follows an established seam, one worker can own it, no product, contract, architecture, sequencing, or proof decision remains, and a credible proof path exists.

```text
RESULT: SINGLE ACTION
Outcome: <observable change>
Owning surface: <bounded implementation surface>
Preserve: <material invariants or compatibility constraints>
Proof: <credible verification path>
```

- Return only these fields.
- Do not create a planning record, alternatives, open-question inventory, prototype, or issue draft.
- Stop after the result.

### Planning checkpoint

Return a checkpoint only when planning cannot complete in the current invocation because the next material resolution needs owner input, unavailable evidence or access, an external action, or another session.

```text
RESULT: PLANNING CHECKPOINT
Outcome: <observable end state>
Established:
- <verified evidence or approved decision>
Unresolved area: <coarse in-scope uncertainty; omit when none>
Next question: <one precise question>
Why it changes the plan: <approach, boundary, dependency, sequence, or proof impact>
Resolve by: <inspection, research, measurement, interview, reference, or prototype>
Owner ask: <one decision or action; omit when the agent can proceed autonomously>
```

- Report conclusions and the next resolution step, not the full planning record.
- Do not produce candidate work before the package condition passes.
- For work that enters the loop, the only successful terminal result is `EXECUTION BRIEF`.

## Planning record

Keep state in the conversation by default. When the effort spans sessions, maintain one canonical record in an owner-approved location with: `Outcome`, `Evidence`, `Decisions`, `Open questions`, `Unresolved areas`, and `Draft execution brief`.

- Keep only verified plan-shaping facts in `Evidence`.
- Keep relevant areas that cannot yet be phrased precisely in `Unresolved areas`; do not invent tasks for them.
- Obtain explicit approval before creating or editing tracker items.

## Frame

- State the observable outcome that execution must make true.
- Inspect relevant repository behavior, boundaries, dependencies, and proof mechanisms.
- Name imposed constraints, explicit exclusions, and qualities that must remain stable.
- Distinguish verified evidence from assumptions and owner choices.
- Challenge a requested mechanism when evidence does not connect it to the outcome.

## Surface

- Run a blindspot pass against the outcome and verified evidence.
- Surface unstated conventions, implicit preferences, missing system facts, external semantics, failure boundaries, and weak proof assumptions.
- Treat a decision or evidence gap as material only when different answers could change the approach, contracts, work boundaries, dependencies, sequencing, or proof.
- Convert a material gap into an open question when it can be stated precisely.
- Keep coarser relevant uncertainty as an unresolved area; do not pre-slice it into speculative work.

## Resolve

- Select one open question using consequence if wrong, uncertainty, downstream influence, and cost to reverse.
- State the resolution contract before investigating:
  - the question;
  - competing answers or claims;
  - what each answer would change;
  - evidence that would distinguish them;
  - the cheapest credible method;
  - the stopping condition.
- Use repository inspection for system facts, primary sources for external semantics, measurement for empirical claims, an owner interview for product choices, a reference for intended semantics, or a disposable prototype when reaction is cheaper than verbal specification.
- Ask owner questions one at a time with verified context, real options, tradeoffs, and a recommendation.
- Treat prototype code as evidence, not production implementation.
- Resolve the question only when evidence supports a decision, plan change, safe deferral, or exact blocker.
- Continue autonomously to the next cycle while the required evidence is safely obtainable in the current invocation.

## Revise

- Record the conclusion, evidence, changed understanding, and alternatives ruled out.
- Update or remove invalidated questions and candidate work.
- Delete stale or duplicated state.
- Do not silently change the outcome; present the proposed change and obtain owner approval.
- When implementation reveals a material planning gap, revise from the new evidence instead of restarting the entire plan.
- Return `PLANNING CHECKPOINT` only under its stated conditions; otherwise continue to `Resolve` or `Package`.

## Package

Package when:

- no identified material decision or evidence gap remains;
- a final blindspot pass surfaces no new high-consequence question;
- remaining uncertainty cannot invalidate the candidate work and has a conservative response or re-entry trigger.

Return:

```text
RESULT: EXECUTION BRIEF
Outcome: <observable end state>
Solution shape:
<concise explanation of the selected approach>
Decisions and evidence:
- <decision> — <supporting evidence>
Constraints:
- <invariant, boundary, or exclusion>
Candidate work:
1. <candidate title>
   Outcome: <observable capability>
   Owning surfaces: <bounded surfaces>
   Dependencies: <true prerequisites; omit when none>
   Constraints: <slice-specific constraints; omit when none>
   Proof: <verification path>
Deferred:
- <remaining uncertainty that cannot invalidate candidate work; omit when none>
Re-entry triggers:
- <implementation discovery that requires planning to resume; omit when none>
Status: Candidate for github-triage; readiness not certified.
```

- Produce the fewest vertical candidates that each deliver and prove an observable capability.
- Run the cold-start test: a fresh triage session must understand the selected approach and evaluate every candidate without recovering the planning conversation.
- Define candidate work in the brief; render issue bodies only when the user requests tracker handoff.
- Do not certify readiness. `github-triage` independently owns readiness, authority, risk, and next-action routing.
- Stop before implementation. `maintainer-orchestrator` owns execution, pilots, review, CI, live proof, and landing; `github-autoreview` owns independent change review.
