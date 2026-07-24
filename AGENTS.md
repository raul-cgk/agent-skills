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

## Codex custom agents

- Select a configured custom agent through the exact `agent_type`; `task_name` labels the child thread and does not select or prove its role.
- Pass `fork_turns: "none"` whenever selecting a different custom `agent_type`. An omitted value defaults to full-history behavior and is incompatible with changing the child role.
- Treat the custom-agent TOML as authoritative for model, reasoning effort, developer instructions, sandbox defaults, nickname candidates, and other role configuration. Do not duplicate its developer instructions in the spawn message.
- Pass only the bounded assignment and evidence required by the child role.
- Never emulate a required custom role with a default or generic child. If the role is absent from the tool schema, rejected, or cannot load, stop the affected work and report the exact capability blocker.
- When role metadata is visible, require it to match the requested role. When it is not visible, a successful spawn using the exact `agent_type` is sufficient activation evidence because unknown or unloadable roles fail the call.
- Keep orchestrated custom agents at root → worker unless a workflow explicitly defines and validates another topology.
- Test changed custom-agent workflows with real exact-role spawns and distinguish tool or session metadata from fields merely read from TOML.

## Connected workflow contract

Use this map when changing connected skills. It is an authoring consistency contract, not a shared runtime dependency; each installed skill must remain self-contained.

`intake → planning when needed → Work Contract → implementation candidate → review/QA/CI → gate → landing/reporting`

Arbitrary GitHub intake may enter through triage: `READY` passes its current execution basis to the named operation, `NEEDS_CONTRACT` routes agent-resolvable contract construction, `OWNER` routes owner-only needs, and `DEFER` leaves active work.

- A **Program Contract** is the optional canonical planning basis for a multi-session or decomposed program: destination, boundaries and principles, decision state and rationale, integrated program map, current position, unresolved owner choices, validation strategy, risks, and re-entry triggers. When present, its proposed slices supply semantic context to `work-contract`; when absent, `work-contract` reconstructs what it needs from a bounded feature, lightweight plan or specification, or ordinary issue. No downstream skill may require planning markers, IDs, hidden artifacts, or an invocation chain. A Program Contract does not certify readiness, create Work Contracts, or grant authority.
- A **plan slice** is a proposed vertical unit of work. It is not ready or authorized work.
- A **Work Contract** is the complete semantic execution basis for one lane: outcome, acceptance criteria, constraints, invariants, boundaries, consumers, non-goals, preservation requirements, dependencies, proof plan, QA applicability, and authority basis. It may be expressed in a request, specification, issue, or other artifact; no consumer may require methodology-specific headings, markers, IDs, provenance, or an invocation chain.
- **Readiness** means an implementer can proceed without material improvisation under authority already granted by the caller or repository rules. It does not require every implementation detail to be prescribed and never creates or expands authority.
- A **Work Contract graph** is the fewest independently landable per-lane Work Contracts needed for selected work, with complete source-obligation coverage and explicit hierarchy, true prerequisites, related work, and shared-surface scheduling constraints.
- **Triage** classifies arbitrary GitHub items as `READY`, `NEEDS_CONTRACT`, `OWNER`, or `DEFER`. `READY` passes through the execution basis actually present and names `IMPLEMENT`, `FIX`, `REVIEW`, or `PROVE`; `NEEDS_CONTRACT` routes agent-resolvable grounding, contract construction, or decomposition without requiring any authoring provenance.
- An **implementation candidate** is one exact commit SHA. Review, QA, and CI evidence apply only to that SHA; a new SHA invalidates every prior gate result.
- A **proof plan** says how behavior will be checked. **Proof execution** is what was run. **Evidence** is the resulting observation or artifact.
- A **gate** is the landing decision for one implementation candidate, based on its work contract and same-SHA evidence. Workers produce findings, evidence, and verdicts; the orchestrator adjudicates them and either returns `READY_TO_LAND` or routes the failure.
- Skill bodies own reasoning; metadata and profiles own invocation, models, tools, and permissions; hooks own enforceable safety; the installer owns distribution. Duplicate a responsibility only as an intentional safety boundary.
- When changing a defined term, state, or output, inspect and update every producer, consumer, profile, hook, installer path, and harness-specific counterpart affected by that change.

## Scope

- Preserve unrelated user changes in dirty worktrees.
- Do not add packaging, release, compatibility, or installation machinery unless the requested behavior requires it.
- Do not install skills into the user's real harness directories unless explicitly requested.

## Skill authoring

- A skill owns its reasoning method: applicability, outcome, observable operations, decision or stopping conditions, and the minimum result needed downstream.
- Descriptions state when the skill applies, not how its workflow operates.
- Write skills as self-contained descriptions of current behavior. State what the skill must do; do not reference previous versions, prior failures, or rejected behavior unless necessary to make the current instruction unambiguous.
- Keep skills thin. Prefer the smallest ordered reasoning structure that carries the behavior.
- Express operations as atomic, verb-led bullets; use prose only where calibration or causal explanation would otherwise be lost.
- Keep only behavior-changing instructions whose noncompliance a reviewer can identify. Delete no-op guidance such as "be thorough," "think carefully," or "write a good response."
- Treat line count as a review signal, not an acceptance criterion. There is no minimum; an ordinary skill should usually remain at or below 150 lines including frontmatter and any reference it requires on every invocation. At 151–200 lines, perform an explicit loss test and justify the remaining material. Above 200 lines, assume the skill needs redesign unless removing material would lose required behavior or break self-contained operation.
- For the loss test, remove each section or instruction in turn and state the observable behavior that would be lost. Delete anything with no material loss.
- Do not game thinness by collapsing independent obligations into dense prose or moving mandatory instructions into references.
- Distill external sources into generalizable decision rules. Do not copy source-specific identity, tone, thresholds, workflow machinery, or examples unless they are necessary in this repository.
- Artifacts and output schemas record reasoning results; they must not substitute for the reasoning method.
- Add a structured output contract only when a downstream consumer needs stable routing or parsing. Every required field must correspond to an operation the skill actually performed, and non-applicable sections must be omitted.
- Add a reference only when keeping the material in `SKILL.md` would obscure the method. The skill must say when the reference is consumed; remove references whose contract is duplicated in the skill body.
- Keep harness-specific mechanics out of the other harness's skill.
- Renames must update every caller and remove the old name unless compatibility is explicitly required.

## Installation

- `install.sh` copies self-contained folders by default.
- `--dev-link` is only for contributors who want installed skills to track repository edits.
- Selecting `maintainer-orchestrator` must also install its companion skills and worker assets.
- Never overwrite unowned user files silently.

## Validation

- Exercise a changed skill in each affected real harness before claiming it works.
- Test bundled scripts, hooks, installers, and configuration directly when they change.
- Verify intentional cross-harness parity directly; do not assume similar files must remain identical.
- Treat syntax, text assertions, and installer smoke tests as structural evidence only.
- Add persistent regression or repository-wide evaluation machinery only when a demonstrated recurring failure justifies it.

## Git

- Work on the current branch by default. Creating a branch or pull request is optional unless the user requests one.
- Direct commits and pushes to `main` are allowed when explicitly authorized.
- Issue linkage is optional. Do not require an issue before starting, committing, pushing, or opening a pull request.
- Commit, push, publish, create issues, or open pull requests only when explicitly authorized.

## Safety

- Never commit credentials, tokens, `.env` files, or private configuration.
- Do not publish private organizational information through skills, examples, evaluations, or documentation.
- Confirm destructive or outward-facing actions before executing them.
