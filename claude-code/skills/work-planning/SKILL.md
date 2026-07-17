---
name: "work-planning"
description: "Use when large or uncertain product or engineering work needs a broad, evidence-grounded plan before implementation, especially when shallow assumptions or premature decomposition could distort the approach."
argument-hint: "<large-or-uncertain-effort>"
model: "opus"
effort: "high"
disable-model-invocation: true
---

# Work Planning

Develop an integrated, evidence-grounded plan that makes the whole effort and its load-bearing uncertainties visible.

- Keep the work in planning scope until the user authorizes production implementation.
- Treat the requested solution and current plan as hypotheses.
- Apply `MAP -> PROBE -> REMAP` with native planning judgment.
- For clear, bounded work, return a straightforward plan.

## Map

- State the observable destination and what must remain stable.
- Inspect relevant repository behavior, boundaries, conventions, dependencies, and proof mechanisms before decomposing work.
- Establish the owner's starting point: what is understood, known to be unresolved, or recognizable only through examples.
- Run a breadth-first blindspot pass and surface the major decision clusters together.
- Compare plausible solution shapes when evidence does not support the requested mechanism.
- Produce an integrated plan early, marking what is established, provisional, and unresolved.

## Probe

- Treat an unknown as material only when different answers could change the approach, contracts, boundaries, dependencies, sequence, or proof.
- Prioritize the few load-bearing unknowns by consequence, uncertainty, downstream influence, and cost to reverse.
- Use repository inspection for system facts, primary sources for external semantics, measurement for empirical claims, references for intended semantics, and disposable prototypes when reaction is cheaper than verbal specification.
- Investigate independent facts in parallel.
- Ask the owner only for choices evidence cannot settle. Include real options, tradeoffs, and a recommendation.
- Batch independent choices; sequence dependent questions so each answer informs the next.
- Treat prototypes as evidence rather than production implementation.

## Remap

- Revise the integrated plan when evidence changes the selected shape, boundaries, sequence, or proof.
- Distinguish decisions and evidence from assumptions, risks, owner choices, and deferred uncertainty.
- Decompose only when behavior and architecture are stable enough.
- Produce the fewest vertical candidates that each deliver and prove an observable capability.
- Give each candidate an outcome, bounded owning surfaces, true dependencies, material constraints, and a proof path.
- When a material unknown cannot be resolved, return the best-current integrated plan, the exact blocker or owner ask, what it could change, and the next evidence step; leave affected work undecomposed.
- Defer non-invalidating uncertainty with a conservative response or re-entry trigger.
- Stop when execution can begin safely and every remaining uncertainty has a conservative response or re-entry trigger.
- Revise the existing plan when implementation produces plan-shaping evidence.

## Result

- Present the plan in the structure that best supports the user's review.
- Put high-leverage decisions before mechanical implementation detail.
- Create or edit planning artifacts when requested or required by repository convention.
- Hand approved tracker publication to `github-issues`; do not render or mutate issues in work-planning.
- Use one canonical record when multi-session continuity would otherwise be lost.
- Make a requested handoff self-contained.
- Mark candidate work as pending independent readiness evaluation.
- Treat execution authority, assignment, and landing as separate decisions.
- End with the plan when the request is planning-only.
