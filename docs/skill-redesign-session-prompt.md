# Skill redesign session prompt

Use this prompt to start one focused task for each remaining skill or closely related group. Replace the bracketed fields before sending it.

```text
We are systematically reassessing and simplifying the skills in this repository for current models. This task covers [SKILL OR RELATED COMPONENTS].

Read AGENTS.md, docs/skill-portfolio-redesign.md, and docs/research/2026-08-12-compact-effective-coding-agent-skills.md before forming a recommendation. The portfolio document contains hypotheses, not approved dispositions. The existing skill-authoring and skill-evaluator skills are also under review: they may contribute useful questions or mechanics, but do not let their current workflow, schemas, or testing expectations control this redesign.

Our objective is not the shortest possible file. It is the smallest clear skill that preserves the expert judgment responsible for most of the behavioral value. Favor method over governance, and treat deletion, merging, moving behavior to another mechanism, or having no skill at all as valid outcomes.

Work in two explicit phases.

## Phase 1 — assessment and proposal only

Do not edit, rename, delete, install, or migrate anything during this phase.

1. Inspect the complete effective implementation:
   - the skill body and bundled references, scripts, templates, or assets;
   - callers, profiles, agents, hooks, installer behavior, documentation, and harness counterpart;
   - relevant repository history and available real-use evidence.
2. Reconstruct the intended behavior independently of the current implementation:
   - the user outcome;
   - the expert judgment or repeatable reasoning the skill should add beyond an ordinary prompt;
   - its applicability boundaries and stopping or proof condition.
3. Research relevant analogues before finalizing the recommendation. Start with the sources already collected in the repository research note, inspect the primary implementations relevant to this skill, and add narrowly targeted primary-source research when the domain is not covered. Distill transferable decision rules; do not copy another author's branding, tone, arbitrary thresholds, or workflow machinery.
4. Critically compare the intended behavior, current implementation, external evidence, and what current models can already do. Identify:
   - valuable expert method to preserve;
   - governance, routing, output ceremony, duplicated model knowledge, formatting overhead, and historical scar tissue to remove;
   - responsibilities better placed in AGENTS.md, metadata or profiles, hooks, scripts, templates, ordinary prompts, or a distinct role;
   - name, description, trigger, overlap, and portfolio-boundary problems;
   - concrete behavioral risks created by both the current version and an over-aggressive ablation.
5. Recommend KEEP, REBUILD, MERGE, MOVE, or DELETE. If it survives, propose a blank-slate method and formatting architecture. Explain what each retained section contributes and what major material should be deleted or moved.

Return a concise but substantive assessment with these headings:

- Intended behavior
- Current behavior and gaps
- Relevant external evidence
- Portfolio and mechanism decision
- Proposed minimal method
- Deletions and migrations
- Risks and open owner decisions

Separate direct evidence from inference. Do not use line count as the verdict. Do not design a test campaign or begin implementation. End after the assessment and wait for my review and explicit approval.

## Phase 2 — implementation only after approval

After I approve or revise the assessment in this task:

1. Implement only the approved direction. Rebuild from the intended behavior rather than trimming the old file paragraph by paragraph.
2. Use clear editorial structure: minimal routing frontmatter, one outcome statement, verb-led sections for distinct operations, atomic bullets, colocated qualifications, consistent terminology, and a proof or stopping condition. Avoid dense paragraphs that hide several independent obligations. Add an output schema only for a real consumer.
3. Update every actual consumer affected by a rename, merge, move, or deletion. Preserve unrelated user work and harness-native differences. Do not add compatibility or workflow machinery unless it is explicitly required.
4. Run structural checks and the smallest representative smoke use needed to catch obvious routing, instruction, installer, or harness failures. Do not block the rewrite on an exhaustive evaluation suite. Treat normal use after installation as the primary evaluation loop.
5. Show the final diff, state exactly what was validated and what remains unproven, and identify the concrete behaviors to watch during normal use.
6. Do not commit, push, publish, install, or remove real installed copies unless I explicitly authorize that action.

If the assessment reveals that another component must be considered with this one, explain why and propose the smallest coherent scope before editing. Do not silently widen the task.
```

## Why the phase boundary matters

The assessment is the owner decision surface. Research should be allowed to change the recommendation before edits make a direction expensive to reverse. Once the direction is approved, implementation should proceed without turning optional comparisons or exhaustive pre-use evaluation into a new gate.

Use one task for components whose disposition is genuinely coupled, such as replacing one skill while deleting its obsolete predecessor. Keep unrelated portfolio decisions in separate tasks so their evidence and owner approvals remain legible.
