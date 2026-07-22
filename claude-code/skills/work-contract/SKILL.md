---
name: "work-contract"
description: "Use when a bounded feature or bug, lightweight plan or specification, selected Program Contract slice, or existing issue set needs readiness resolution and compilation into one or more per-lane Work Contracts, with optional GitHub publication. Do not use for whole-program planning, queue triage, implementation, review, or general issue administration."
argument-hint: "<bounded request, plan, selected slice, or existing issue set>"
model: "opus"
effort: "high"
---

# Work Contract

Determine whether selected work can proceed without material improvisation, then compile every settled obligation into the fewest complete per-lane Work Contracts.

- Accept bounded requests, lightweight plans or specifications, selected Program Contract slices, and existing issues without requiring upstream markers or artifacts.
- Preserve the caller's scope and distinguish authority to structure, publish, implement, and land. Never create or expand authority.
- Treat GitHub as an optional publication target, not the purpose of the reasoning.

`GROUND -> RESOLVE -> COMPILE -> CHALLENGE -> CONFIRM -> PUBLISH -> VERIFY`

## Ground

- Lock the exact bounded request or selected slice, intended next operation, current decisions, source evidence, repository reality, and authority basis.
- Read repository rules and the material sources, comments, code, history, consumers, contracts, dependencies, and proof mechanisms needed for a cold start.
- Distinguish whole-program context from the selected work. Do not reconstruct a Program Contract when none is needed.
- Surface contradictions among the source, repository, caller instructions, and existing issues; do not silently choose among load-bearing claims.
- Take the short path when one bounded contract is already clear.
- Escalate to whole-program planning only when unresolved product, destination, or architecture uncertainty would reshape the overall outcome or decomposition.

## Resolve

- Treat an unknown as material only when different answers could change behavior, an external contract, boundaries, consumers, dependencies, preservation, sequencing, or proof.
- Resolve cheap discoverable evidence directly. Use repository research for system facts, primary sources for external semantics, measurement for empirical claims, and a disposable prototype when reaction is the cheapest oracle.
- Ask the owner only for product or contract judgment, access, waiver, or authority that evidence cannot supply.
- Treat work as ready only when an implementer can proceed without material improvisation under identified existing authority; leave non-load-bearing implementation choices open.
- For each unresolved condition, return why it changes execution, who or what can resolve it, the cheapest next evidence step, and the observation permitting re-entry.
- Route unresolved work as `RESEARCH`, `PROTOTYPE`, `OWNER`, `DEPENDENCY`, `PLANNING`, or `DEFER`; reserve `PLANNING` for the whole-problem uncertainty defined above. Do not compile affected work as ready.

## Compile

- Extract outcomes, acceptance criteria, constraints, invariants, boundaries, consumers, settled mechanisms, non-goals, preservation requirements, dependencies, authority, and proof obligations.
- Keep one Work Contract when one bounded worker can deliver and prove the outcome.
- Otherwise produce the fewest vertical, independently landable Work Contracts. Merge layer-only work unless a separately landable enabling or migration change is necessary.
- Map every source obligation to its owning contract or contracts and every contract to a source outcome or necessary enabling obligation.
- Assign an obligation to the earliest lane whose outcome can satisfy it; repeat only cross-lane invariants or preservation duties.
- Distinguish parent or sub-issue hierarchy, true blocked-by prerequisites, related work, and shared-mutable-surface scheduling constraints. Keep dependencies necessary and acyclic.
- Use expand, migrate, and contract lanes only when a wide change cannot otherwise land green; size them by independently safe blast radius.
- Do not create routine review, QA, CI, landing, or recovery contracts.
- Preserve worker discretion over volatile recipes and file lists unless a mechanism or path is itself contractual.

## Challenge

- Prove complete source coverage and reject orphan work or attractive additions outside the selected scope.
- Run the cold-start test for a fresh orchestrator, implementer, reviewer, and QA worker without the authoring conversation.
- Require each lane to contain no unresolved product or external-contract choice, make one coherent observable improvement, and land green subject only to declared prerequisites.
- Make ownership, shared surfaces, named consumers, invariants, and preservation requirements visible.
- Map every acceptance criterion to a credible observable oracle exercised by that lane's outcome; require preservation and rollback proof when migration risk makes them material.

## Confirm

- Return the proposed Work Contract or graph before outward mutation. When publication is not requested, stop with that artifact.
- Treat an explicit request to create one exact bounded issue as publication authority for that issue and its requested metadata.
- Obtain approval before publishing multiple issues, changing a parent, applying inferred metadata, or otherwise mutating existing tracker state.
- A draft or publication request without implementation authority may preserve stable proposed contract material but remains `NOT READY - OWNER`.

## Publish and verify

- Search the target scope for obvious duplicates before creating tracker state; surface an existing item instead of silently duplicating it.
- Follow required issue templates while preserving the complete Work Contract semantics.
- Publish one GitHub implementation issue per Work Contract. Do not combine independently landable lanes in one issue or create container-only issues.
- Discover live issue types, labels, projects, milestones, and relationship support. Apply metadata only when requested or unambiguous.
- Create prerequisites before dependents and use native relationships when supported; otherwise record stable textual relationships.
- Read back every created body, relationship, and requested metadata value.
- Preserve successful URLs after a later failure and report the exact partial state and bounded recovery action.

## Result contract

Omit non-applicable fields. A Work Contract may use different headings when its semantics remain complete.

```text
STATUS: READY | NOT READY

WORK CONTRACT                         # one per READY lane
Lane status: READY
Title: <standalone observable outcome>
Grounding: <selected source and verified repository evidence>
Authority: <structure, publish, implement, and land bases or absences>
Outcome: <what becomes true>
Acceptance criteria: <observable conditions>
Boundaries and consumers: <ownership, exclusions, named consumers, shared surfaces>
Constraints and decisions: <load-bearing constraints and selected mechanisms>
Invariants and preservation: <behavior that must remain true>
Dependencies and coordination: <hierarchy, blockers, related work, scheduling>
Non-goals: <plausible but unauthorized work>
Proof plan: <criterion-to-oracle mapping and QA applicability>

GRAPH: <relationships among multiple contracts; omit for one>
COVERAGE: <source obligation -> owning contract; contract -> source basis>
PUBLICATION: <not requested | awaiting approval | verified URLs and state>

NOT READY                             # omit READY-only fields
Grounding:
Authority:
Route: RESEARCH | PROTOTYPE | OWNER | DEPENDENCY | PLANNING | DEFER
Unresolved condition:
Why it changes execution:
Resolver and cheapest next evidence:
Re-entry observation:
Stable proposed material: <optional, explicitly non-executable>
```

For a graph, an overall `NOT READY` result may retain independently landable `READY` lanes only when the blocker cannot change them. Keep every affected obligation in `NOT READY` and state the dependency and re-entry condition.
