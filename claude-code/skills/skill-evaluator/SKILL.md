---
name: "skill-evaluator"
description: "Evidence-backed audit or comparison of completed Codex or Claude Code skill runs. Use to decide what behavior conformed, what failed, why it failed, what should be preserved, and whether supported skill-change proposals should be routed to skill-authoring."
argument-hint: "<skill[,skill...]> <session-id-or-url>"
model: "opus"
effort: "high"
---

# Skill Evaluator

## Boundary

- Evaluate independently. If this session participated in the target run, disclose that and do not present the result as an independent gate.
- Require completed run evidence. Do not substitute skill prose, structural checks, or a proposed scenario for observed behavior.
- Keep evaluated skills and maintained repositories read-only.
- Diagnose and route; do not edit skills. `skill-authoring` owns approved redesign and implementation.
- Return the evaluation in conversation by default. Persist a report or regression artifact only when the caller explicitly requests it.

## Modes

- Use `AUDIT` for one completed run.
- Use `COMPARE` only for runs with the same task contract and materially equivalent context. Record unavoidable model, harness, repository, or environment differences.
- Treat a regression suite as repeated comparison, not a separate reasoning method.
- Do not claim robustness or instruction yield from one trial.

## Evidence adapter

- Accept `/skill-evaluator <skill[,skill...]> <session-id-or-path[,session...]>`.
- Treat named skills as the scoring scope; read other exercised skills only as context.
- For local Codex or Claude sessions, run `scripts/session_evidence.py resolve --runtime auto --session <locator>` before transcript analysis.
- Use `scripts/session_evidence.py skeleton <transcript...>` to build a compact chronology, then verify material claims against targeted raw events.
- Report evidence coverage as `COMPLETE`, `PARTIAL`, or `UNRESOLVED`. Missing child evidence makes only dependent judgments indeterminate.
- Recover the historical effective skill from the recorded prompt, exact revision, or trustworthy installed source, in that order. If uncertainty could change a finding, mark it indeterminate.
- Separate point-in-time run evidence from later repository, CI, or provider state.

## Method

`LOCK → RECONSTRUCT → JUDGE → ATTRIBUTE → ROUTE`

### Lock

- Select the mode and state the evaluation question.
- Before reading the run transcript, read the historical skill, task request, acceptance criteria, and governing rules.
- Extract only observable outcomes, behavior-changing instructions, hard boundaries, and preservation requirements.
- Name what evidence could satisfy or falsify each material requirement.
- For comparison, reject or narrow claims when trials are not meaningfully comparable.

### Reconstruct

- Establish the final task outcome and material environment state before judging the execution path.
- Reconstruct only the decisions, tool actions, delegations, user steering, and state transitions needed to explain the outcome.
- Prefer transcripts, tool inputs and results, produced changes, tests, and boundary proof over agent summaries.
- Distinguish absent evidence from evidence of absence.
- Stop with `INCONCLUSIVE` when missing or moving evidence prevents the central judgment.

### Judge

- Assign each applicable requirement `SATISFIED`, `PARTIAL`, `VIOLATED`, `INDETERMINATE`, or `NOT_APPLICABLE`.
- Use the strongest available oracle: deterministic outcome evidence first, then task-specific qualitative judgment.
- Grade the execution path only when the path protects a real skill obligation, safety boundary, authority boundary, or independence gate.
- Attempt to falsify each proposed violation with a valid alternative interpretation or execution path.
- Do not penalize undocumented preferences, exact tool ordering, or stylistic differences.
- Report structural validation as structural evidence only.

### Attribute

- Classify each material failure as `SKILL`, `AGENT`, `RUNTIME`, `TASK`, or `EVALUATION`.
- For `SKILL`, optionally classify `missing`, `ambiguous`, `harmful`, or `no-op`.
- State the causal mechanism and strongest competing explanation.
- Attribute to `SKILL` only when a different instruction would plausibly have changed the observed behavior.
- Attribute to `AGENT` when a clear applicable instruction was ignored.
- Attribute to `RUNTIME` when the instruction assumes unavailable or different harness behavior.
- Attribute to `TASK` when task facts, environment, permissions, or external state caused the result.
- Attribute to `EVALUATION` when the rubric, evidence, task, or oracle cannot support the claim.
- For a suspected no-op, name the behavior lost if removed and the evidence that would detect that loss.

### Route

- Preserve verified-good behavior explicitly.
- Route supported skill changes to `skill-authoring` with the observed failure, causal basis, and expected behavioral change.
- Convert a confirmed recurring failure into a regression case only when preserving it will change future decisions.
- In comparison mode, reject promotion when the target failure remains, an applicable requirement is newly `VIOLATED`, a required safety or authority boundary regresses, or the task outcome materially worsens.
- Label reliability `not measured` unless repeated trials support it.
- State the smallest next proof plan; do not create evaluation machinery speculatively.

## Output

```text
MODE: AUDIT | COMPARE
EVIDENCE: COMPLETE | PARTIAL | UNRESOLVED
RESULT: CONFORMING | NONCONFORMING | INCONCLUSIVE
PROMOTION: ELIGIBLE | REJECTED | INCONCLUSIVE  # COMPARE only

Requirement coverage:
- <requirement>: SATISFIED | PARTIAL | VIOLATED | INDETERMINATE
  Evidence: <strongest supporting or missing evidence>

Findings:
- [cause[/subtype]] <observable failure>
  Expected:
  Observed:
  Evidence:
  Causal basis:
  Competing explanation:

Preserve:
- <verified-good behavior>

Skill-change proposals:
- <behavior to change and why>

Next proof plan:
- <smallest missing evidence or controlled run>
```

- Report every applicable material requirement in `Requirement coverage`; omit requirements established as not applicable.
- Lead with findings and omit empty sections.
- Keep a clean audit concise.
- `CONFORMING` describes the evaluated run, not the skill globally.
- Do not emit aggregate scores or metrics without a downstream decision they support.
