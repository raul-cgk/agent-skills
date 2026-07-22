---
name: "work-planning"
description: "Use when large or uncertain product or engineering work needs whole-program discovery, evidence-grounded decisions, proposed vertical slices, and durable cross-session continuity."
argument-hint: "<large-or-uncertain-effort>"
model: "opus"
effort: "high"
disable-model-invocation: true
---

# Work Planning

Develop the smallest durable program plan that makes the destination, decision state, evidence, and proposed vertical slices visible.

- Keep the work in planning scope until production implementation is separately authorized.
- Treat the requested solution and current plan as hypotheses.
- Apply `MAP -> PROBE -> REMAP` breadth-first.
- For clear, bounded, decision-complete work, return a straightforward plan without creating program machinery.

## Map

- State the observable destination, success boundary, scope, governing principles, and what must remain stable.
- Inspect relevant repository behavior, consumers, boundaries, conventions, dependencies, and proof mechanisms before decomposing work.
- Establish the owner's starting point: what is understood, unresolved, or recognizable only through examples.
- List every currently material decision cluster before investigating any one deeply.
- Record each cluster's plausible shapes, current belief or status, impact if wrong, and evidence or owner judgment needed.
- Treat alternatives as credible hypotheses, not token options; do not invent alternatives where the route is already established.
- For genuine ambiguity, state what evidence would reject the preferred shape and what a competing explanation predicts better.
- Produce an integrated program map early, marking what is established, provisional, and unresolved.

## Probe

- Treat an unknown as material only when different answers could change the approach, contracts, boundaries, dependencies, sequence, or proof.
- Prioritize the few load-bearing unknowns by route-changing consequence, uncertainty, downstream influence, and cost to reverse.
- Give each material probe a compact contract: question, decision affected, why it is load-bearing, evidence oracle, falsifier or competing explanation, sufficiency condition, and result.
- Use repository inspection for system facts, primary sources for external semantics, measurement for empirical claims, references for intended semantics, and disposable prototypes when reaction is cheaper than verbal specification.
- Investigate independent probes in parallel and sequence only real dependencies.
- Stop a probe when its sufficiency condition is met or further evidence cannot change the route; record residual uncertainty instead of researching by default.
- Ask the owner only for choices evidence cannot settle. Batch independent choices and include real options, consequences, and a recommendation.
- Treat prototypes as evidence rather than production implementation.

## Remap

- Update the integrated map and evidence-to-decision state when evidence changes the selected shape, boundaries, sequence, or proof.
- Challenge the preferred shape against the strongest credible alternative and state what the alternative explains better.
- When a reference product influenced the shape, justify each adopted element from target constraints or evidence rather than resemblance alone.
- Classify every material cluster as `ESTABLISHED`, `PROVISIONAL`, `OWNER_REQUIRED`, `PROBE_REQUIRED`, `DEFERRED`, or `OUT_OF_SCOPE`.
- Leave work affected by `OWNER_REQUIRED` or `PROBE_REQUIRED` undecomposed.
- When blocked, return the best-current program map, exact blocker or owner ask, route impact, and re-entry action.
- Defer non-invalidating uncertainty only with a conservative response and re-entry trigger.
- Produce the fewest vertical slices that each deliver and prove an observable capability.
- Test each slice: name the capability, verify true prerequisites, state what is lost if removed, explain why merging would harm independent delivery, proof, or safe migration, and name the proof it unlocks. Merge or remove slices that fail.
- Stop when the program shape and unaffected slice boundaries are stable enough for downstream use; readiness remains a separate decision.
- Re-enter `MAP -> PROBE -> REMAP` when implementation or external change triggers plan-shaping evidence.

## Program Contract

For qualifying multi-session or decomposed programs, create or update one canonical Program Contract. It is a planning basis, not a readiness result, Work Contract, or grant of authority.

```text
# Program Contract
Status: PLANNING BASIS - NOT READINESS OR AUTHORIZATION

## Destination
Observable outcome:
Success boundary:

## Boundaries and principles
In scope:
Out of scope:
Must preserve:
Governing principles:

## Decision state
| Cluster | State | Decision or belief | Alternatives | Evidence and rationale | Residual uncertainty | Re-entry trigger |

## Program map
| Slice | Observable capability | Owning surfaces and boundaries | True dependencies | Proof unlocked | Why separate | State |

## Current position
Evidence checkpoint:
Established now:
Next handoff:
Blocked or awaiting:

## Owner choices
| Decision | Why owner | Options and consequences | Recommendation | Affected decisions or slices |

## Validation strategy
Program-level oracles:
Cross-slice invariants:
End-to-end proof:

## Risks and re-entry
| Risk or deferred uncertainty | Conservative response | Re-entry trigger | Affected decisions or slices |

## Optional downstream context
Selected proposed slice(s):
Status: PENDING_READINESS
Supplies: outcome, boundaries, decision context, dependencies, proof, and unresolved conditions
```

- Record only material route-shaping information; link evidence rather than copying it.
- Omit `Owner choices` when empty.
- Mark every proposed slice `PENDING_READINESS`; do not certify readiness or infer execution, assignment, publication, or landing authority.
- Treat proposed slices as program units, not lane Work Contracts. When present, a selected slice supplies its observable outcome, owning boundaries, settled decisions and rationale, true dependencies, proof unlocked, and unresolved or re-entry conditions.
- Keep work-planning optional. Downstream `work-contract` may instead start from a bounded feature, lightweight plan or specification, or ordinary issue and reconstruct missing outcome, boundaries, decisions, dependencies, proof, risk, and authority from that input.
- Require no Program Contract, planning marker, decision ID, hidden artifact, or invocation chain downstream. `work-contract` owns readiness resolution, lossless per-lane decomposition, Work Contract creation, and optional GitHub publication.
- Update the same Program Contract on re-entry. Do not create parallel roadmap, status, planning, or handoff files that restate evolving program state.
- When a Work Contract is published as an implementation issue, that issue is the lane's contract; when a Program Contract exists, reference it instead of duplicating its evolving decision ledger, program map, or status.
- Do not resolve readiness, author Work Contracts, or publish issues in work-planning.
- End with the plan or Program Contract when the request is planning-only.
