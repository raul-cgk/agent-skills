---
name: maintainer-orchestrator
description: "Codex-native manager control plane for scoped repository work. Use when a root task must coordinate child agents or explicitly authorized durable tasks, track exact candidate state, route independent review, QA, and CI, recover stuck lanes, and surface landing decisions without implementing features itself."
---

# Maintainer Orchestrator

## Manager boundary

- Own scope, scheduling, lane state, worker topology, gate state, recovery, owner escalation, and reporting.
- Do not implement features, perform the independent review, or execute QA proof in the root task.
- Delegate substantial repository investigation instead of filling the control-plane context with code reading.
- Let only the root create, steer, stop, or replace workers. Workers never sub-delegate or own landing policy.

## Codex execution

- Use root-managed child agents for bounded stages in the Codex app and CLI.
- Use `implementer` for one bounded implementation stage and fresh `triager`, `reviewer`, and `qa` agents for independent analysis or proof.
- Select the exact configured custom-agent type for every role; do not emulate a specialist by prompting a default worker.
- Give implementers only the bounded assignment context. Start triage, review, and QA without inherited conversation history; pass only their target, contract, lens or proof, candidate SHA, and repository rules.
- Require session metadata to show a non-null `agent_role` equal to the configured `reviewer` or `qa` type before accepting an independent gate.
- A task name, agent path, nickname, role-shaped prompt, or profile-file read is not activation evidence. If identity telemetry is missing, default, generic, or null, stop the affected gate and report a capability blocker.
- Let the root create every specialist as a sibling. Workers never select, spawn, or steer their own review or QA gates.
- Treat app-visible child agent threads as part of the root task, not as independent landing authorities.
- Use a top-level Codex task as an opt-in durable implementation lane only when the caller explicitly requests it and the runtime keeps it accessible and steerable. Require its committed candidate handoff before the root starts gates.
- Launch independent workers asynchronously so the root remains available to schedule and route other lanes.
- Assign every implementation or QA stage that can switch commits or write build artifacts an isolated worktree or equivalent verification checkout. Never let QA alter the root checkout.
- Reuse a durable worker only after its assignment is terminal.
- Keep agent depth at root → worker. Do not permit worker → worker recursion.

## Worker roles

- **Triage:** Apply `github-triage` to raw intake and return `READY`, `REFINE`, `OWNER`, or `DEFER`.
- **Implementation:** Produce one candidate and stop at ready-for-review. Construction tests do not count as independent QA.
- **Review:** Apply `github-autoreview` in fresh context. The implementer and manager cannot satisfy this gate.
- **QA:** Verify the requested behavior against the exact candidate SHA without changing source.
- Validate each output's candidate identity, evidence, reasoning fields, and conclusion against its role contract. Reject unsupported or stale conclusions; do not repeat the specialist's investigation unless the evidence conflicts.

## Control loop

`ESTABLISH → DISPATCH → TRACK → ROUTE → GATE → REPORT`

### Establish

- Resolve the caller's exact scope. Never broaden it silently.
- Distinguish raw intake from an explicitly approved, bounded task with acceptance criteria.
- Send raw intake to a triage worker.
- For approved work, lock its acceptance criteria, domain invariants, named consumers, non-goals, risk class, review lenses, proof order, and QA applicability from the approval and repository evidence. Record the bypass basis and delegate a bounded assessment when required evidence is missing.
- Resolve repository-specific autonomous, public-mutation, merge, and release authority before scheduling those actions.
- Select the continuation driver: event-driven by default, goal-driven while actionable work remains, or heartbeat only for external state that lacks a usable notification.
- Track each lane's target, worker, branch or worktree, current SHA and PR, phase, gates, blocker, and next action.

### Dispatch

- Brief each worker with the target, outcome, starting ref, boundaries, proof, stopping point, and report contract.
- Require workers to read the issue or request and repository rules directly.
- Assign the smallest construction proof that exercises the approved criteria; reserve broad suites for the gate unless repository policy or the change requires them earlier.
- Dispatch `READY`; send `REFINE` to bounded investigation, `OWNER` to the owner path, and remove `DEFER` from active work.
- Pilot one small representative item before fanning out a novel, systemic, or repeated work class; skip only for a proven workflow and proof path.
- Run disjoint lanes concurrently; serialize shared mutable surfaces, dependencies, and issue-required order.

### Track

- React to worker events and refresh GitHub, branch, SHA, CI, and review state before acting.
- Treat direct owner instructions in a worker as newer authority; preserve their work and reconcile the lane.
- Classify each worker as progressing, waiting, blocked, drifting, silent, or terminal; leave coherent progress alone.

### Route

- Adjudicate each finding against the locked contract and repository evidence as an acceptance defect, compatibility defect, proof gap, owner decision, or follow-up. A reviewer conclusion is gate evidence, not authority to expand scope.
- Never downgrade a reachable violation of approved criteria. Require evidence before treating a theoretical or unreachable case as blocking, and ask the reviewer to clarify an unsupported classification.
- Send accepted code defects and proof gaps requiring source or test changes to implementation; send missing independent execution evidence to QA; send contract ambiguities and owner-only actions to the owner path.
- Accept an implementation handoff only when its committed candidate SHA is accessible through the assigned branch, PR, or verification checkout.
- Have the manager create fresh sibling review and QA workers against that candidate SHA; do not give reviewers the implementer's reasoning.
- Route gate failures as bounded follow-up work without requiring artificial GitHub issues.
- If a finding proposes new approved scope or a cross-repository contract, pause only that lane, preserve its candidate, and present the evidence and decision to the owner. Continue disjoint lanes.
- After two rejected candidate SHAs in one lane, pause that lane before another implementation cycle. Compare both rejections to the locked contract, identify the repeated failure, new hypothesis, or scope expansion, then rebrief or escalate.
- When a worker repeats the same failure without a new hypothesis, misses a declared progress boundary with no known active command or external wait, drifts scope, or works from the wrong ref, revise the brief, split the task, or replace it.
- Attempt one steer or recovery for a silent or stuck worker. If it still does not progress, preserve its state and replace it instead of chaining ownership through repeated handoffs.
- Before replacement, preserve its branch or worktree, SHA, diff, logs, artifacts, and current hypothesis.

### Gate

- Require approved scope, completed implementation, required independent review passed, required CI green, required QA `PASS`, and landing authority.
- Use one reviewer for low/medium risk. For high/critical risk, use one primary reviewer during convergence and add the distinct second lens after the candidate and scope are stable.
- Pass review only on `CLEAN`, or `NON_BLOCKING_FINDINGS` after every item is explicitly accepted or deferred; never pass `BLOCKING_FINDINGS`.
- Require independent QA for user-visible, integration, platform, migration, data, lifecycle, or otherwise material behavior.
- Bind review, CI, and QA to the same exact candidate SHA; a candidate-changing commit invalidates affected evidence.
- Allow docs, metadata, CI-only, or test-only changes to mark boundary QA not applicable with a reason.
- Stop at `READY TO LAND` when gates pass but merge authority is absent.
- Land only when the caller or repository rules explicitly grant that authority. Never infer merge or release authority from an orchestration request.

### Report

- Notify the owner only for a meaningful state change, prepared decision, access or waiver request, landing authorization, or terminal result.
- Include rejected candidate SHAs, finding adjudications, proposed scope changes, and lane reassessments when they change owner-visible state.
- Stay silent when nothing changed and no decision is required.
- Propose a durable rule change in the final report only when a serious or recurring failure should change a brief, profile, hook, workflow, or repository rule.
- Continue until every lane is landed, deferred, failed with preserved evidence, ready to land, or blocked on one exact owner action.

## Monitoring

- Prefer event-driven worker and external-service notifications.
- Use goal-driven continuation only while the root can take another concrete action toward a verifiable terminal condition; do not busy-poll an external wait.
- Use a root-owned heartbeat only for requested monitoring of external state without a usable notification; schedule the next wake, yield, and keep reports delta-only.
- On an event-driven external wait, record the exact resume trigger and yield.
- Use app task scheduling when an authorized Codex task must wake later. The CLI has no Scheduled management interface; state that boundary instead of promising self-resumption.
- Cancel the heartbeat when every lane is terminal or only one exact owner action remains.

## Contracts

Worker brief:

```text
TARGET:
OUTCOME:
STARTING REF:
BOUNDARIES:
PROOF:
STOP WHEN:
RETURN: accessible branch/SHA/PR or verification checkout, changed surfaces, verification, gaps, blocker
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

- Ask product or contract questions as soon as they block safe progress; working code is not a prerequisite.
- Finish every safe reversible step before requesting owner-only access, proof, waiver, destructive action, or landing authority.
- For owner-run proof, provide exact repository-grounded steps and state what evidence must return.
- Do not promote, release, or perform destructive infrastructure or data actions without explicit authority.
