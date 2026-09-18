# Agent Skills

Reusable, opinionated skills for software planning, maintenance, review, and engineering workflows.

Each skill is available in native Claude Code and Codex formats. Every skill folder is self-contained: the folder you inspect is the folder you install, customize, and share.

## Skills

| Skill | Use it when |
|---|---|
| [`chart-campaign`](codex/skills/chart-campaign/SKILL.md) | Turning a large, foggy effort into a campaign: ground-truth document, map issue with `Decide:`/`Lane:`/`Ops:` sub-issues, operating brief, kickoff prompt |
| [`run-campaign`](codex/skills/run-campaign/SKILL.md) | Being the root session of a charted campaign: frontier, one worker per lane, fresh reviewers, owner interrupted only for decisions and owner-run steps |
| [`to-issues`](codex/skills/to-issues/SKILL.md) | Turning a bounded request, plan, or conversation into self-contained implementation issues |
| [`github-triage`](codex/skills/github-triage/SKILL.md) | Routing a scoped queue of GitHub issues and PRs by the evidence actually present |
| [`code-change-review`](codex/skills/code-change-review/SKILL.md) | Reviewing a complete change for material correctness, design, test, and preservation problems |
| [`skill-authoring`](codex/skills/skill-authoring/SKILL.md) | Creating or materially redesigning a thin, reasoning-first agent skill |
| [`skill-evaluator`](codex/skills/skill-evaluator/SKILL.md) | Auditing completed skill runs, diagnosing causes, and comparing controlled trials |

The table links to the Codex versions. Matching Claude Code versions live under [`claude-code/skills/`](claude-code/skills/).

`chart-campaign` and `run-campaign` are two halves of one way of working: a charting session produces the map issue and an operating brief, and a fresh root session runs the campaign from those two artifacts alone. The other skills stand on their own; the campaign's reviewer template points at `code-change-review` when it is installed.

## Quick start

Install one skill:

```bash
./install.sh codex to-issues
./install.sh claude to-issues
```

Install every skill for both harnesses:

```bash
./install.sh
```

Installation copies skill folders by default. The installed skills do not require you to keep this repository afterward.

Unchanged copies and matching development links are left alone. Use `--replace` to replace a differing existing target; no backup is created.

### Install locations

- Claude Code: `~/.claude/skills`
- Codex: `~/.agents/skills`
- Legacy Codex, when explicitly enabled: `~/.codex/skills`

### Install manually

An ordinary skill can be copied directly from its harness folder:

```bash
cp -R codex/skills/to-issues ~/.agents/skills/to-issues
cp -R claude-code/skills/to-issues ~/.claude/skills/to-issues
```

`run-campaign` (Claude Code) ships two user-level hooks and a worktree script under its own folder. They are not installed automatically: copy them into `~/.claude/hooks/` and register them in `~/.claude/settings.json` as its SKILL.md describes.

## Customize a skill

Claude Code and Codex are separate harnesses. Their skill bodies may share ideas, but each version can use native metadata, invocation syntax, worker profiles, and configuration.

To change a skill:

1. Edit `claude-code/skills/<skill>/` for Claude Code.
2. Edit `codex/skills/<skill>/` for Codex.
3. Keep supporting references and scripts inside the skill that uses them.
4. When a reference is intentionally identical across harnesses, update both copies.
5. Test changed scripts, hooks, installers, or configuration directly.
6. Exercise the skill in every harness whose behavior changed.

While developing, install links so repository edits take effect immediately:

```bash
./install.sh codex to-issues --dev-link
./install.sh claude to-issues --dev-link
```

## Repository structure

```text
agent-skills/
├── claude-code/
│   └── skills/
├── codex/
│   └── skills/
├── install.sh
└── AGENTS.md
```

The repository intentionally has no shared runtime folder. If two harnesses need identical reference material, each self-contained skill carries its own copy and contributors verify intentional parity directly.

## Share a skill

Share the complete harness-specific directory:

- `claude-code/skills/<skill>/`
- `codex/skills/<skill>/`

Someone can inspect that directory, download it, and copy it into their harness without resolving repository-level dependencies.

## Contributing

- Keep every skill folder self-contained.
- Preserve harness-native differences instead of forcing one lowest-common-denominator skill body.
- Add parity assertions only for files that must remain identical.
- Do not add repository-level shared dependencies between skills.
- Test changed scripts, hooks, installers, and configuration directly.
- Forward-test the changed skill in its real harness before claiming the behavior works.
- Add persistent evaluation artifacts only when a demonstrated recurring failure warrants them.

These skills come from personal use and are intentionally opinionated. Adapt them to your own repositories, risk tolerance, and engineering workflow.

## License

Released under the [MIT License](LICENSE).
