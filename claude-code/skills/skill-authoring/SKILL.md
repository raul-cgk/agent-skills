---
name: "skill-authoring"
description: "Create a new Codex or Claude Code skill, or materially redesign an existing skill's reasoning method, boundaries, structure, or downstream contract. Do not use for metadata-only edits or retrospective run evaluation."
argument-hint: "<new-or-existing-skill>"
model: "opus"
effort: "high"
---

# Skill Authoring

- Read repository rules and existing skill conventions before designing.
- Treat a skill as a behavioral intervention, not a documentation exercise.
- Stay in design mode until the owner approves the reasoning method and responsibility boundaries.
- For an existing skill, preserve verified-good behavior and remove accidental complexity.
- Use completed-run findings from `skill-evaluator` as evidence when available; do not perform retrospective evaluation here.

## Authoring loop

`FRAME → DISTILL → DESIGN → COMPRESS → CHALLENGE → PROVE`

### Frame

- Define applicability, intended outcome, downstream consumer, authority, stopping conditions, and non-goals.
- Name the observed unassisted-agent failure the skill should prevent.
- For an existing skill, inspect its full effective prompt, callers, profiles, hooks, references, and available run evidence.
- State the behavioral delta: without the skill the agent tends to do X; with it the agent should observably do Y.
- Stop and resolve the skill's purpose before drafting when that delta is unclear.

### Distill

- Read relevant sources before becoming anchored to the current implementation.
- Separate universal principles, context-specific techniques, source baggage, and tensions between sources.
- Convert retained principles into decision rules that change observable behavior.
- Resolve tensions explicitly; do not combine conflicting advice into vague prose.
- Omit source-specific identity, tone, thresholds, examples, and workflow machinery unless the target context requires them.

### Design

- Define the smallest ordered sequence of reasoning operations that produces the outcome.
- For each operation, name what the agent establishes, the evidence it uses, and the decision it enables.
- Keep reasoning in the skill; artifacts and output schemas record results rather than substitute for the method.
- Assign invocation, models, tools, and permissions to metadata or agent profiles; enforceable safety to hooks; distribution to installers; behavioral proof to real harness runs.
- Add a structured output contract only when a downstream consumer needs stable routing or parsing.
- Preserve harness-native differences without copying one harness's mechanics into the other.
- Present the proposed method, responsibility map, output contract, deletions, and pressure scenarios. Stop for owner approval before editing.

### Compress

- Rewrite operations as atomic, verb-led bullets in execution order.
- Use prose only when calibration or causal explanation would otherwise be lost.
- Apply the repository's effective-length policy and loss test.
- Remove no-op instructions, duplicated contracts, exhaustive catalogs, and artifact-maintenance prose.
- Do not hide mandatory instructions in always-loaded references or dense paragraphs.
- Keep a reference only when it materially clarifies the method and the skill names when to consume it.
- Require only output fields produced by an actual reasoning operation; omit non-applicable sections.

### Challenge

- Test whether an agent can comply by producing plausible prose without improving its understanding.
- Look for missing operations, contradictory rules, hidden assumptions, overreach, and context-specific baggage.
- Pressure-test representative, known-failure, adversarial, ambiguous, and genuinely clean cases.
- Verify that clean cases do not create unnecessary work and difficult cases produce a specific decision or escalation.
- Generate a fresh-context independent-review prompt that reads the source material before the local skill and reviews reasoning quality, source distillation, instruction yield, responsibility boundaries, and scenario behavior.
- Treat the authoring session's self-review as preparation, not the independent gate.

### Prove

- Implement only the approved design and scope.
- Run repository structural checks required by local rules.
- Exercise representative behavior in the real harness before claiming the skill works.
- Separate structural validation, documented scenarios, and executed behavioral proof in the report.
- If behavioral execution is deferred, state that clearly and provide exact fresh-session prompts.
- Do not commit, push, publish, or install without explicit authorization.

## Checkpoints

Before implementation, return:

- behavioral delta;
- distilled principles and resolved tensions;
- proposed reasoning loop and responsibility map;
- output contract, only if needed;
- deletions and loss-test result;
- pressure scenarios;
- explicit approval request.

After implementation, return:

- changed surfaces;
- effective prompt size;
- structural validation performed;
- behavioral proof performed or still missing;
- independent-review prompt;
- remaining uncertainties and authorization needed.
