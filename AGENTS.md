# AGENTS.md — agent-skills

Instructions for agents modifying this repository. These are repository rules, not a general workflow for using the installed skills.

## Repository structure

- Claude Code skills live under `claude-code/skills/`; Codex skills live under `codex/skills/`.
- Keep each skill folder independently inspectable, installable, and shareable. Store its references, scripts, templates, and assets inside that folder.
- Do not introduce repository-level shared runtime dependencies between skills.
- Preserve harness-native behavior. Claude Code and Codex implementations may differ.
- When content must remain identical across harnesses, keep a copy in each skill and verify parity directly.

## Responsibility boundaries

- Put task-specific reasoning and judgment in skills.
- Put invocation, model, tool, permission, and sandbox configuration in metadata or agent profiles.
- Put enforceable safety restrictions in hooks and repeatable fragile mechanics in scripts.
- Keep installation and distribution behavior in the installer.
- Do not impose a repository-wide planning, readiness, issue, review, or orchestration ontology on otherwise independent skills.

## Changes

- Preserve unrelated user changes in dirty worktrees.
- Inspect an existing skill's effective prompt, callers, profiles, hooks, scripts, and harness counterpart before changing its behavior.
- When renaming, merging, or deleting a component, update its actual consumers and remove obsolete paths unless compatibility is explicitly required.
- Do not add packaging, release, compatibility, installation, or evaluation machinery unless the requested behavior requires it.
- Do not install skills into real harness directories unless explicitly requested.

## Skill quality

- Start from the intended user outcome and the expert judgment the skill must add beyond an ordinary prompt.
- Keep only content whose removal creates a concrete, observable behavioral loss. Do not use line count or formatting compliance as a proxy for quality.
- Prefer the smallest clear method that produces the intended behavior. Do not preserve terminology, schemas, or workflow steps solely because existing components use them.
- Add a stable output schema only when a real consumer needs it. Omit non-applicable output rather than emitting empty ceremony.
- Treat descriptions as routing metadata: state what the skill does and when it applies.

## Portfolio redesign

- For portfolio assessment or redesign work, read `docs/skill-portfolio-redesign.md` and treat every listed disposition and format as a hypothesis to test, not an approved target.
- Ground a redesign in intended behavior, the current implementation, relevant evidence, and owner judgment. Controlled comparisons are optional diagnostics, not a prerequisite for making a usable improvement.
- Existing meta-skills such as `skill-authoring` and `skill-evaluator` are themselves under review. They may supply useful context or mechanics, but their current workflows, checkpoints, schemas, and handoffs do not override an owner-approved redesign direction.

## Project skills

- `plan-project` and `lead-project` are two sessions of one way of working. The map issue the planning session writes is the contract between them; keep what `plan-project` puts in the map and what `lead-project` reads from it in step. Neither skill saves files into the project: project state lives on the tracker.
- The Claude Code `lead-project` folder carries the worktree scripts and two hooks (a merge gate and a brief injector, both inactive unless a saved brief exists); test them directly when changed.
- Templates and examples in this repository carry no client names, hosts, ticket numbers, or other private detail.

## Validation

- Run the smallest safe checks needed to make a changed component usable. Do not require an exhaustive evaluation campaign before a judgment-led rewrite can be tried.
- Treat normal use as the primary behavioral evaluation loop: record concrete successes and failures, then refine the component from that evidence.
- Distinguish early smoke evidence from structural checks and longer-term usage evidence; do not claim more validation than was performed.
- Test changed scripts, hooks, installers, and configuration directly.
- Add persistent regression infrastructure only when recurring evidence justifies its maintenance cost.

## Git and safety

- Work on the current branch by default. Do not require an issue, branch, or pull request unless the user or repository requires one.
- Commit, push, publish, create issues, open pull requests, or install changes only when explicitly authorized.
- Never commit credentials, tokens, `.env` files, or private configuration.
- Do not publish private organizational information through skills, examples, evaluations, or documentation.
- Confirm destructive or outward-facing actions before executing them.
