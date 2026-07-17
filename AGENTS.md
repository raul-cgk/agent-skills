# AGENTS.md — agent-skills

Instructions for agents modifying this repository. These rules are repository-specific and are not intended as global Claude Code or Codex policy.

## Repository contract

- Claude Code skills live under `claude-code/skills/`.
- Codex skills live under `codex/skills/`.
- Each skill folder must be independently inspectable, installable, and shareable.
- Keep every reference, script, template, or asset inside the skill that uses it.
- Do not introduce repository-level shared runtime dependencies.
- Preserve harness-native behavior; Claude and Codex versions do not need identical skill bodies.
- When a reference must remain identical across harnesses, keep one copy in each skill and add or preserve a parity assertion.

## Scope

- Do exactly what the user requested.
- Missing referenced file or required context: stop and ask rather than guessing.
- Preserve unrelated user changes in dirty worktrees.
- Do not add packaging, release, compatibility, or installation machinery unless the requested behavior requires it.
- Do not install skills into the user's real harness directories unless explicitly requested.

## Skill authoring

- A skill owns its reasoning method: applicability, outcome, observable operations, decision or stopping conditions, and the minimum result needed downstream.
- Descriptions state when the skill applies, not how its workflow operates.
- Write skills as self-contained descriptions of current behavior. State what the skill must do; do not reference previous versions, prior failures, or rejected behavior unless necessary to make the current instruction unambiguous.
- Keep skills thin. Prefer the smallest ordered reasoning structure that carries the behavior.
- Express operations as atomic, verb-led bullets; use prose only where calibration or causal explanation would otherwise be lost.
- Keep only behavior-changing, reviewable instructions. Delete no-op guidance such as "be thorough," "think carefully," or "write a good response."
- A reviewer must be able to identify concrete noncompliance with every instruction.
- Treat line count as a review signal, not an acceptance criterion. There is no minimum; an ordinary skill should usually remain at or below 150 lines including frontmatter and any reference it requires on every invocation. At 151–200 lines, perform an explicit loss test and justify the remaining material. Above 200 lines, assume the skill needs redesign unless removing material would lose required behavior or break self-contained operation.
- For the loss test, remove each section or instruction in turn and state the observable behavior that would be lost. Delete anything with no material loss.
- Do not game thinness by collapsing independent obligations into dense prose or moving mandatory instructions into references.
- Distill external sources into generalizable decision rules. Do not copy source-specific identity, tone, thresholds, workflow machinery, or examples unless they are necessary in this repository.
- Artifacts and output schemas record reasoning results; they must not substitute for the reasoning method.
- Add a structured output contract only when a downstream consumer needs stable routing or parsing. Every required field must correspond to an operation the skill actually performed, and non-applicable sections must be omitted.
- Keep responsibilities separated: skill bodies own reasoning; metadata and agent profiles own invocation, models, tools, and permissions; hooks own enforceable safety; installers own distribution. Do not repeat the same contract across layers unless the redundancy is an intentional safety boundary.
- Add a reference only when keeping the material in `SKILL.md` would obscure the method. The skill must say when the reference is consumed; remove references whose contract is duplicated in the skill body.
- Keep harness-specific mechanics out of the other harness's skill.
- Renames must update every caller and remove the old name unless compatibility is explicitly required.

## Installation

- `install.sh` copies self-contained folders by default.
- `--dev-link` is only for contributors who want installed skills to track repository edits.
- Selecting `maintainer-orchestrator` must also install its companion skills and worker assets.
- Never overwrite unowned user files silently.

## Validation

- Validate in proportion to the changed behavior.
- Exercise a changed skill in each affected real harness before claiming it works.
- Test bundled scripts, hooks, installers, and configuration directly when they change.
- Verify intentional cross-harness parity directly; do not assume similar files must remain identical.
- Treat syntax, text assertions, and installer smoke tests as structural evidence only.
- Add a persistent regression artifact only when a demonstrated recurring failure makes it useful.
- Do not introduce repository-wide evaluation machinery by default.

## Git

- Work on the current branch by default. Creating a branch or pull request is optional unless the user requests one.
- Direct commits and pushes to `main` are allowed when explicitly authorized.
- Issue linkage is optional. Do not require an issue before starting, committing, pushing, or opening a pull request.
- Prefer conventional commit formatting when practical, but do not block work on it.
- Commit, push, publish, create issues, or open pull requests only when explicitly authorized.

## Safety

- Never commit credentials, tokens, `.env` files, or private configuration.
- Do not publish private organizational information through skills, examples, evaluations, or documentation.
- Confirm destructive or outward-facing actions before executing them.
