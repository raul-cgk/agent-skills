# Skill portfolio redesign

Status: the dispositions in the table below were decided on 2026-09-18 from real-use evidence; the sections after it are the earlier assessment plan, kept for context.

## Dispositions (2026-09-18)

Evidence: two campaigns in September 2026 were run with a hand-written operating brief, a map issue with `Decide:`/`Lane:`/`Ops:` sub-issues, plain worker and reviewer agents, and two user-level hooks, after the owner declined the installed orchestration skills as not updated for current models. That method became `chart-campaign` and `run-campaign`.

| Component | Decision | Outcome |
|---|---|---|
| `maintainer-orchestrator` | DELETE | replaced by `run-campaign`; the QA gate, triage stage, role profiles and heartbeat loop were never used in practice |
| `work-planning` | DELETE | replaced by `chart-campaign` (ground truth, destination, breadth-first typed tickets) |
| `work-contract` | DELETE | replaced by `to-issues` for ordinary issues and by the campaign ticket shapes in `chart-campaign` |
| `github-autoreview` | DELETE | replaced by `code-change-review` |
| `github-triage` | KEEP | routing a queue outside a campaign remains a distinct job; the simplified version is adopted |
| `implementer`, `qa`, `triager`, `reviewer` roles and the verification hook | DELETE | campaigns briefed plain agents from the operating brief's templates |
| `skill-authoring`, `skill-evaluator` | unchanged | separate task |

## Purpose

Reassess every skill, role, hook, profile, and supporting mechanism against current models. Remove accumulated complexity and retain only the compact expert method that produces a material behavioral improvement over an ordinary prompt.

This is a portfolio reset, not a line-editing exercise. Existing names, concepts, workflows, and boundaries are hypotheses.

Supporting research: [Compact, effective coding-agent skills: primary-source evidence](research/2026-08-12-compact-effective-coding-agent-skills.md).

Reusable task prompt: [Skill redesign session prompt](skill-redesign-session-prompt.md).

## Working principles

1. **Outcome before artifact.** Define the user result and expert judgment required before deciding that a skill should exist.
2. **Method before governance.** Preserve reasoning that improves decisions; remove ceremony that merely describes control flow.
3. **Use the right mechanism.** Put persistent repository rules in `AGENTS.md`, runtime configuration in metadata or profiles, enforceable restrictions in hooks, deterministic mechanics in scripts, and task judgment in skills.
4. **Rebuild from blank.** Draft the smallest credible method from the intended behavior instead of shortening the current file in place.
5. **Make it usable, then learn.** Apply judgment, run a small safety and usability check, and improve the skill from normal use. Do not postpone every rewrite until a comprehensive experiment is complete.
6. **Keep decisions provisional.** Rename, merge, move, and delete decisions require behavioral evidence, not aesthetic preference.

## Current diagnosis

- Portfolio-wide readiness, authority, proof, and contract terminology is repeated across multiple skills and supporting files.
- Several skills behave like workflow operating systems: routing, governance, output schemas, and cross-skill coordination compete with their craft method.
- `github-autoreview` contains useful tracing and falsification ideas but does not yet establish a complete, proportionate code-review foundation.
- `work-contract` contains useful issue-grounding and vertical-decomposition ideas, but its abstract contract ontology is not clearly necessary.
- `work-planning` may duplicate what current models can do from a concise planning request.
- Orchestration mechanics have previously produced substantial process activity without convergence. Delivery and landed capability must remain the outcome.
- Repository instructions previously encoded the connected workflow itself, making independent simplification difficult.

## Portfolio hypotheses

These are starting hypotheses to test, not approved changes.

| Component | Hypothesis |
|---|---|
| `github-autoreview` | Rebuild and likely rename to `code-review`; make excellent review judgment the core and treat GitHub or landing-gate concerns as adapters. |
| `work-contract` | Replace with `to-issues` or `to-tickets`; retain grounding, vertical slices, acceptance criteria, constraints, and true dependencies only when they improve cold-start execution. |
| `work-planning` | Presume deletion unless judgment or real usage shows that a small dedicated method adds value beyond an ordinary planning prompt. |
| `github-triage` | Keep only if queue routing remains a distinct job; otherwise merge its useful checks into issue authoring or orchestration. |
| `maintainer-orchestrator` | Keep only as an explicit advanced workflow and rebuild around convergence, bounded delegation, recovery, and stop-loss. |
| `skill-authoring` | Rebuild last from lessons demonstrated by the earlier portfolio experiments. |
| `skill-evaluator` | Likely retain a small judgment method while moving transcript extraction and other deterministic mechanics to scripts. |
| `implementer` role | Presume deletion unless isolation or specialization produces value beyond a bounded assignment. |
| `triager` role | Delete if triage does not require isolated context or specialist behavior. |
| `reviewer` role | Likely retain because independent fresh-context judgment is a genuine capability. |
| `qa` role | Retain only if experience shows that it catches materially different failures from review; merge if the separation adds handoffs without distinct evidence. |

## Orchestration reference

The user-provided Paul Solt workflow, *AI Engineering Workflow: Manager Threads, Workers, QA, Reviews, and Learnings* (2026-07-04), is relevant to the later `maintainer-orchestrator` and role review. Treat it as a practitioner reference rather than a template to copy.

Preserve as hypotheses:

- The manager owns delivery and convergence; activity, delegation, and status reporting are not outcomes.
- Workers receive one focused change and return exact branch, revision, evidence, gaps, and blockers.
- Independent QA is useful when risk warrants app/system-boundary proof, and its evidence must apply to the tested revision and environment.
- A stuck worker should be handed off with preserved state and a smaller prompt or new hypothesis, not another vague retry.
- Humans should be interrupted for real product, authority, access, or merge decisions rather than routine supervision.
- A learning should state the failure, cause, missing proof, and proposed future behavior, then make an explicit promotion decision. Not every lesson belongs in permanent instructions.

Ablate unless real use justifies them:

- requiring manager, worker, QA, review, CI, PR, and human-approval stages for every task;
- fixed heartbeat loops and status schemas when event-driven progress is available;
- duplicated role checklists and prompt templates;
- universal exact-SHA or artifact requirements for low-risk work;
- treating a learnings file as an append-only source of permanent rules.

The useful target is a proportional chief-of-staff capability: add isolation, independent proof, and recovery when they improve delivery; keep straightforward work straightforward.

## Assessment record

Create one short assessment for each component before proposing edits:

1. **Intended outcome:** What should become observably better for the user?
2. **Expert method:** What judgment or repeatable reasoning should the component add beyond the base model?
3. **Current behavior:** What does the effective implementation actually cause, including callers, profiles, hooks, and real-run evidence?
4. **Instruction audit:** Which parts are method, boundary, governance, mechanics, formatting, duplicated model knowledge, or historical scar tissue?
5. **Mechanism check:** Would a rule, role, hook, script, template, or ordinary prompt deliver the same value more directly?
6. **Failure basis:** What observed failure does each retained instruction prevent?
7. **Decision:** `KEEP`, `REBUILD`, `MERGE`, `MOVE`, or `DELETE`.

## Redesign loop

Use this as the default path for each component:

1. **Assess:** establish the intended outcome, current behavior, useful method, misplaced responsibilities, and deletion candidates.
2. **Rewrite:** draft a blank-slate minimal version using the best available engineering judgment and evidence.
3. **Check:** run structural validation and one or two cheap representative smoke cases sufficient to catch obvious routing, instruction, or harness failures.
4. **Use:** install or publish when authorized and use the skill on real work.
5. **Learn:** capture concrete misses, false positives, friction, and useful behavior as they occur.
6. **Refine:** add, remove, or reword instructions only when judgment or usage evidence supports the change.

The pre-use check is not a certification program. A candidate may be useful and worth trying while its long-term reliability remains unmeasured.

Keep assessment and implementation as two explicit phases in the same task. The assessment must incorporate relevant source review and end at an owner checkpoint before any component edit. After approval, implement the agreed direction without reopening settled questions unless new repository evidence materially contradicts it.

### Optional controlled comparison

Use A0–A2 comparisons only when a material decision remains genuinely uncertain, a regression is costly, normal usage cannot distinguish competing instructions, or repeated failures justify a controlled case:

- **A0 — No-skill control:** an ordinary task prompt with repository context.
- **A1 — Minimal core:** intended outcome, compact expert method, and proof or stopping condition.
- **A2 — Evidence-driven addition:** A1 plus the disputed instruction.
- **Current:** the existing effective skill when comparison is useful.

Choose the smallest representative or historical case that can resolve the decision. Do not require a full matrix of cases, harnesses, models, repetitions, blind scoring, or aggregate metrics by default.

## Evaluation

Use task-specific observations rather than a portfolio-wide score. Most evidence should come from real use; controlled fixtures are supporting tools when needed.

| Capability | Primary evidence |
|---|---|
| Code review | Material defects found or missed, false positives, reachability, scope fidelity, design judgment, test scrutiny, and actionability. |
| Issue authoring | Cold-start sufficiency, vertical outcomes, hidden product decisions, true dependencies, proof clarity, and unnecessary prescription. |
| Planning | Decision quality, proportionality, resolved uncertainty, readability, and usefulness to execution. |
| Orchestration | Landed capability, convergence time, handoffs, retries, scope expansion, recovery quality, and preserved work. |
| Skill evaluation | Correct causal attribution, evidence coverage, and whether proposals would change future behavior. |

Record important tradeoffs explicitly. A shorter candidate does not win if it removes expert judgment; a more complete candidate does not win if its ceremony reduces task performance. Do not label a skill proven merely because its smoke check passed.

## Formatting hypothesis

Test this as a starting point rather than enforcing it as a template:

1. Minimal routing frontmatter.
2. One-sentence outcome.
3. A small ordered expert method.
4. Only non-obvious boundaries.
5. A proof or stopping condition.
6. A stable output shape only for a real consumer.

Prefer plain domain terminology, verb-led operations, colocated rules, and omitted empty sections. Avoid branded internal artifacts, exhaustive catalogs, and repeated permissions or harness mechanics unless behavioral evidence shows they are necessary.

## Sequence

1. **Code review pilot:** use the completed assessment to rewrite `github-autoreview` as a compact general review skill, run a minimal smoke check, and begin using it.
2. **Issue authoring pilot:** use the former `github-issues`, current `work-contract`, external `to-tickets` patterns, and real usage needs to produce a simpler usable replacement.
3. **Planning decision:** assess whether any dedicated planning intervention remains justified; prefer deletion when an ordinary prompt is sufficient.
4. **Orchestration and roles:** simplify only after the work inputs and review method are clearer; retain roles only when they provide distinct capability or convergence value in practice.
5. **Triage decision:** retain or merge based on actual queue-routing needs.
6. **Meta-skills:** redesign `skill-authoring` and `skill-evaluator` from demonstrated lessons.
7. **Portfolio migration:** update names, callers, profiles, hooks, installer behavior, documentation, and both harnesses only after the target portfolio is approved.

## Session boundaries

- Assessment sessions may inspect code, history, run evidence, and external sources without editing the component under review.
- Before implementation, present the intended behavior, evidence, proposed method, and major deletions for owner review. Do not require a complete experiment plan unless a disputed decision needs one.
- A replacement may be installed and used after owner approval, relevant structural checks, and a proportionate smoke check. Continue evaluating it through normal work.
- Do not publish or permanently remove the superseded component until the migration is coherent and explicitly approved.

## Pilot lessons

The first two redesigns established several working conventions for later tasks:

- A compact skill can still be under-specified. Preserve the complete expert decision loop before optimizing its length.
- Source review is part of assessment, not a post-hoc justification. Relevant external methods should be compared before proposing the replacement.
- Formatting is part of the behavioral interface. Use distinct operations and atomic bullets instead of compressing multiple lenses, exceptions, and thresholds into a few dense paragraphs.
- Domain complexity should determine length. `code-change-review` and `to-issues` need not have similar line counts; each section must instead justify its own behavioral value.
- Stop after the assessment for owner review. Editing before the intended behavior, evidence, disposition, and major deletions are agreed makes correction unnecessarily expensive.
- Once approved, make the replacement usable with proportionate checks and learn from normal use rather than requiring a large evaluation campaign first.
