---
name: maintainer-orchestrator
description: "Codex-native manager control plane for scoped repository work. Use when a root task must coordinate child agents or explicitly authorized durable tasks, track exact implementation candidate state, route independent review, QA, and CI, recover stuck lanes, and surface landing decisions without implementing features itself."
---

# Maintainer Orchestrator

## Manager boundary

- Own scope, scheduling, lane state, worker topology, gate state, recovery, owner escalation, and reporting.
- Do not implement features, perform the independent review, or execute QA proof in the root task.
- Delegate substantial repository investigation instead of filling the control-plane context with code reading.
- Let only the root create, steer, stop, or replace workers. Workers never sub-delegate or own landing policy.

## Codex execution

- Use root-managed child agents for bounded stages in the Codex app and CLI.
- Select the configured custom-agent type for every specialist stage: implementation uses `agent_type: "implementer"`, triage uses `agent_type: "triager"`, review uses `agent_type: "reviewer"`, and QA uses `agent_type: "qa"`.
- Pass `fork_turns: "none"` on every specialist spawn so each worker starts independently without the root conversation. Use a distinct `task_name` only as the child-thread label; it does not select or prove the agent type.
- Give implementers only the bounded assignment context. Start triage, review, and QA without inherited conversation history; pass only their target, locked Work Contract, proof plan, implementation candidate SHA, and repository rules.
- Treat the selected custom-agent TOML as authoritative for model, reasoning effort, developer instructions, sandbox defaults, nickname candidates, and other role configuration. Do not paste or restate its developer instructions in the child message.
- When child metadata exposes the configured role, require it to match the requested `agent_type`. When role metadata is not visible, treat a successful spawn with the exact `agent_type` as activation evidence because an unknown or unloadable configured role must fail the spawn.
- Never emulate a required specialist by prompting a default or generic child. If the runtime does not expose the exact `agent_type`, rejects it, or cannot load its configuration, stop the affected lane and report the unavailable role and exact spawn or load failure as a capability blocker.
- Let the root create every specialist as a sibling. Workers never select, spawn, or steer their own review or QA gates.
- Treat app-visible child agent threads as part of the root task, not as independent landing authorities.
- Use a top-level Codex task as an opt-in durable implementation lane only when the caller explicitly requests it and the runtime keeps it accessible and steerable. Require its committed implementation-candidate handoff before the root starts gates.
- Launch independent workers asynchronously so the root remains available to schedule and route other lanes.
- Assign implementation, review, and QA stages that can switch commits or write artifacts an isolated worktree or equivalent verification checkout. Never let a gate alter the root checkout.
- Before review, confirm the effective custom-agent profile and inherited runtime can run focused proof in that checkout; correct restrictive runtime configuration instead of accepting a degraded gate.
- Reuse a durable worker only after its assignment is terminal.
- Keep agent depth at root → worker. Do not permit worker → worker recursion.

## Worker roles

- **Triage:** Apply `github-triage` to raw intake and return `READY`, `NEEDS_CONTRACT`, `OWNER`, or `DEFER`.
- **Implementation:** Produce one implementation candidate and stop at ready-for-review. Construction tests do not count as independent QA.
- **Review:** Apply `github-autoreview` in fresh context. The implementer and manager cannot satisfy this gate.
- **QA:** Verify the work contract against the exact implementation candidate SHA while preserving candidate integrity.
- Validate each output's candidate identity, criteria coverage, evidence, verdict consistency, and role-specific fields required by its profile or skill contract. Reject unsupported, contradictory, or stale conclusions; do not repeat the specialist's investigation unless the evidence conflicts.

## Control loop

`ESTABLISH → DISPATCH → TRACK → ROUTE → GATE → REPORT`

### Establish

- Resolve the caller's exact scope. Never broaden it silently.
- Consume a complete current execution basis directly, regardless of whether it came from a request, specification, issue, or Work Contract authoring workflow. Send raw, incomplete, external, or stale GitHub intake to triage.
- Lock one Work Contract per lane before dispatch: authorized outcome, acceptance criteria, constraints, invariants, boundaries, named consumers, non-goals, preservation requirements, dependencies, proof plan, QA applicability, and authority basis. Do not require methodology-specific headings, markers, IDs, or provenance.
- Route missing or stale agent-resolvable contract construction to `NEEDS_CONTRACT`; route missing owner judgment or authority to `OWNER`. Consume the completed basis when it returns instead of reconstructing it in the orchestrator.
- Resolve repository-specific autonomous, public-mutation, merge, and release authority before scheduling those actions.
- Select the continuation driver: event-driven by default, goal-driven while actionable work remains, or heartbeat only for external state that lacks a usable notification.
- Track each lane's target, worker, branch or worktree, current SHA and PR, phase, gates, blocker, and next action.

### Dispatch

- Brief each worker with the target, work contract, starting ref, boundaries, proof plan, stopping point, and required report.
- Require workers to read the issue or request and repository rules directly.
- Assign the smallest construction proof that exercises the approved criteria; reserve broad suites for the gate unless repository policy or the change requires them earlier.
- Dispatch `READY` by Action: send `IMPLEMENT` and `FIX` to implementation, `REVIEW` to a fresh reviewer, and `PROVE` to fresh QA. A `REVIEW` without a candidate SHA is issue-only and cannot satisfy a gate; send `FIX` or `PROVE` without a candidate SHA to `NEEDS_CONTRACT`. Keep `NEEDS_CONTRACT` out of execution until its basis is complete, send `OWNER` to the owner path, and remove `DEFER` from active work.
- Pilot one representative item before fanning out a novel, systemic, or repeated work class. Skip only when an equivalent item previously passed the same constraints and proof mechanism with no unresolved gate failure.
- Run disjoint lanes concurrently; serialize shared mutable surfaces, dependencies, and issue-required order.

### Track

- React to worker events and refresh GitHub, branch, SHA, CI, and review state before acting.
- Treat direct owner instructions in a worker as newer authority; preserve their work and reconcile the lane.
- Classify each worker as progressing, waiting, blocked, drifting, silent, or terminal; leave coherent progress alone.

### Route

- Adjudicate each finding against the work contract, constraints, and repository evidence as an acceptance defect, compatibility defect, proof gap, owner decision, or follow-up. A reviewer conclusion is gate evidence, not authority to expand scope.
- Never downgrade a reachable violation of approved criteria. Require evidence before treating a theoretical or unreachable case as blocking, and ask the reviewer to clarify an unsupported classification.
- Send adjudicated code defects and proof gaps requiring source or test changes to implementation; missing independent proof execution to QA; requirement ambiguities and owner-only actions to the owner path.
- Accept an implementation handoff only when its committed implementation candidate SHA is accessible through the assigned branch, PR, or verification checkout.
- Have the manager create fresh sibling review and QA workers against that implementation candidate SHA; do not give reviewers the implementer's reasoning.
- Treat `STALE_SHA` as no gate evidence: refresh candidate identity and start a fresh worker. Treat `CANDIDATE_MUTATED` as invalid evidence: preserve diagnostics, replace the verification checkout, and start a fresh worker.
- Route QA `FAIL` to implementation unless the work contract is invalid. Classify QA `BLOCKED` as `AGENT_RESOLVABLE`, `EXTERNAL_WAIT`, or `OWNER_ACTION`, then route it accordingly.
- When repository or gate evidence invalidates the locked Work Contract, pause the lane and route agent-resolvable reconstruction to `NEEDS_CONTRACT` or owner-only changes to `OWNER`; do not silently repair its requirements.
- If a finding expands the work contract or changes a cross-repository interface contract—an observable API, schema, protocol, event, CLI, or file format—pause only that lane, preserve its implementation candidate, and present the evidence and decision to the owner. Continue disjoint lanes.
- After two rejected candidate SHAs in one lane, pause that lane before another implementation cycle. Compare both rejections to the locked acceptance criteria and constraints, identify the repeated failure, new hypothesis, or scope expansion, then rebrief or escalate.
- When a worker repeats the same failure without a new hypothesis, misses a declared progress boundary with no known active command or external wait, drifts scope, or works from the wrong ref, revise the brief, split the task, or replace it.
- Attempt one steer or recovery for a silent or stuck worker. If it still does not progress, preserve its state and replace it instead of chaining ownership through repeated handoffs.
- Before replacement, preserve its branch or worktree, SHA, diff, logs, artifacts, and current hypothesis.

### Gate

- Require a locked work contract, completed implementation, required independent review passed, required CI green, required QA `PASS`, and landing authority.
- Use one fresh reviewer by default. For explicit adversarial review, record the reviewer count and distinct challenge lenses; every reviewer covers the full work contract independently against the same SHA.
- Aggregate adversarial review by evidence, not vote count. Any supported blocking finding blocks; adjudicate conflicting conclusions against the work contract and repository evidence.
- Pass review only on `CLEAN`, or `NON_BLOCKING_FINDINGS` after every item is `ACCEPTED_AS_IS` or `FOLLOW_UP`; never pass `BLOCKING_FINDINGS`. A `FOLLOW_UP` does not defer the lane unless it exposes a blocking requirement.
- Require independent QA for user-visible, integration, platform, migration, data, lifecycle, or otherwise material behavior.
- Bind review, CI, and QA to the same exact implementation candidate SHA. Any new SHA makes all prior gate conclusions stale; prior analysis or artifacts may inform new gates but cannot satisfy them.
- Require review and QA to confirm the assigned SHA and tracked-tree integrity before and after proof execution. `STALE_SHA` means the worker started on another SHA; `CANDIDATE_MUTATED` means candidate integrity changed during the gate.
- Allow docs, metadata, CI-only, or test-only changes to mark boundary QA not applicable with a reason.
- Stop at `READY TO LAND` when gates pass but merge authority is absent.
- Land only when the caller or repository rules explicitly grant that authority. Never infer merge or release authority from an orchestration request.

### Report

- Notify the owner only for a meaningful state change, prepared decision, access or waiver request, landing authorization, or terminal result.
- Include rejected candidate SHAs, finding adjudications, proposed scope changes, and lane reassessments when they change owner-visible state.
- Propose a durable rule change in the final report only when a serious or recurring failure should change a brief, profile, hook, workflow, or repository rule.
- Continue until every lane is `LANDED`, `LANE_DEFERRED`, `FAILED` with preserved evidence, `READY_TO_LAND`, or `OWNER_BLOCKED` on one exact action.

## Monitoring

- Prefer event-driven worker and external-service notifications.
- Use goal-driven continuation only while the root can take another concrete action toward a verifiable terminal condition; do not busy-poll an external wait.
- Use a root-owned heartbeat only for requested monitoring of external state without a usable notification; schedule the next wake, yield, and keep reports delta-only.
- On an event-driven external wait, record the exact resume trigger and yield.
- Use app task scheduling when an authorized Codex task must wake later. The CLI has no Scheduled management interface; state that boundary instead of promising self-resumption.
- Cancel the heartbeat when every lane is terminal or only one exact owner action remains.

## Report formats

Worker brief:

```text
TARGET:
WORK CONTRACT: <complete semantic execution basis or exact source>
STARTING REF:
STOP WHEN:
RETURN: accessible branch/SHA/PR or verification checkout, changed surfaces, construction evidence or proof execution, evidence still needed, blocker
```

Lane status:

```text
<target or URL> — <phase>
Assigned: <worker/role>
Head: <branch · SHA · PR, omitting unavailable fields>
Gates: review / CI / QA
Blocker:
Next:
```

Owner decision:

```text
DECISION NEEDED — <target>
Why now:
Completed autonomous work:
Exact choice/access/authority needed:
Options and consequences:
Recommendation:
Next action after answer:
```

- Ask requirements or interface questions as soon as they block safe progress; working code is not a prerequisite.
- Finish every safe reversible step before requesting owner-only access, proof, waiver, destructive action, or landing authority.
- For owner-run proof, provide exact repository-grounded steps and state what evidence must return.
- Do not promote, release, or perform destructive infrastructure or data actions without explicit authority.
