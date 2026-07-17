# Agent Skills

Reusable, opinionated skills for software planning, maintenance, review, and engineering workflows.

Each skill is available in native Claude Code and Codex formats. Every skill folder is self-contained: the folder you inspect is the folder you install, customize, and share.

## Skills

| Skill | Use it when |
|---|---|
| [`skill-authoring`](codex/skills/skill-authoring/SKILL.md) | Creating or materially redesigning a thin, reasoning-first agent skill |
| [`work-planning`](codex/skills/work-planning/SKILL.md) | Developing broad, evidence-grounded plans for large or uncertain product and engineering work |
| [`github-issues`](codex/skills/github-issues/SKILL.md) | Authoring and publishing bounded GitHub issues or dependency-linked issue sets |
| [`github-triage`](codex/skills/github-triage/SKILL.md) | Classifying GitHub issues and checking whether they are ready for autonomous work |
| [`maintainer-orchestrator`](codex/skills/maintainer-orchestrator/SKILL.md) | Managing worker lanes, independent review and QA, CI, recovery, and landing decisions without implementing in root |
| [`github-autoreview`](codex/skills/github-autoreview/SKILL.md) | Reviewing a change independently with root-cause and scope evidence |
| [`skill-evaluator`](codex/skills/skill-evaluator/SKILL.md) | Auditing completed skill runs, diagnosing causes, and comparing controlled trials |

The table links to the Codex versions. Matching Claude Code versions live under [`claude-code/skills/`](claude-code/skills/).

## Quick start

Install one skill:

```bash
./install.sh codex github-triage
./install.sh claude github-triage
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
cp -R codex/skills/github-triage ~/.agents/skills/github-triage
cp -R claude-code/skills/github-triage ~/.claude/skills/github-triage
```

Use the installer for `maintainer-orchestrator`. That workflow also needs `github-triage`, `github-autoreview`, implementation/review/QA profiles, and harness-specific hook or configuration files.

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
./install.sh codex github-triage --dev-link
./install.sh claude github-triage --dev-link
```

## Repository structure

```text
agent-skills/
├── claude-code/
│   ├── skills/
│   ├── agents/
│   └── hooks/
├── codex/
│   ├── skills/
│   ├── agents/
│   └── config-snippets/
├── install.sh
└── AGENTS.md
```

The repository intentionally has no shared runtime folder. If two harnesses need identical reference material, each self-contained skill carries its own copy and contributors verify intentional parity directly.

## Share a skill

Share the complete harness-specific directory:

- `claude-code/skills/<skill>/`
- `codex/skills/<skill>/`

Someone can inspect that directory, download it, and copy it into their harness without resolving repository-level dependencies.

Share `maintainer-orchestrator` through the repository rather than as a lone folder so its installer can include the complete workflow.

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
