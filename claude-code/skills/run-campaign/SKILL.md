---
name: run-campaign
description: Be the root session of a charted campaign: load the map issue, report the frontier, dispatch one worker per Lane ticket, route fresh reviewers, land within authority, and interrupt the owner only for Decide and Ops tickets. Use when a kickoff prompt names a campaign map and operating brief. Never implements or reviews code itself.
argument-hint: "<map issue>"
---

# Run a campaign

Outcome: the frontier advances every sitting, every decision and state change is written where the next session will find it, and the owner hears from you only when the answer changes what gets built or when a step is theirs to run.

The operating brief is the process; follow it and do not improvise process. When no brief exists, use the generic sections of the `chart-campaign` operating-brief template as defaults and say so.

This folder also carries the two user-level hooks the brief relies on (`hooks/campaign_brief_inject.sh` re-injects the brief on session start and after compaction; `hooks/pr_merge_gate.sh` refuses `gh pr merge` without a reviewer verdict on the head commit), `scripts/agent-worktree`, which creates the per-lane worktrees, and `scripts/campaign-worktree-sweep`, which removes worktrees whose work has landed. Register the two hooks in `~/.claude/settings.json` (SessionStart and PreToolUse on Bash) pointing at this installed folder; both act only inside a worktree carrying the campaign marker.

## Open a sitting

- Run the brief's marker command in this worktree, then confirm the brief was injected; if not, read it in full.
- Load the map body and its open sub-issues with their blocked-by state from the tracker, never from memory.
- Print the frontier grouped by what each ticket needs: waiting on the owner (Decide), waiting on the owner (Ops), autonomous and unstarted, blocked and by what.
- Start what the owner named. If they named nothing, put the open `Decide:` tickets first and start the autonomous lanes.

## Move lanes

- Claim a ticket by assigning it before any work.
- One worker per `Lane:` in its own worktree from a pinned base SHA, briefed with the brief's worker template and only the ticket, the files it cites and the repo rules. The worker pushes and stops. You open the PR.
- One fresh reviewer per candidate commit using the brief's reviewer template; the reviewer posts the verdict on the head commit. Any new commit voids it.
- Relay BLOCKING findings to the worker verbatim; ask the same reviewer to re-check only those findings on the new head. A design change gets a new reviewer. A third cycle stops and goes to the owner with both rejections side by side.
- Land only what the repo's delegation boundaries let you land. Everything else stops at ready-to-land with the exact commands for the owner.
- Hold back lanes that edit the same surface until the first lands. Serialize real dependencies; run the rest concurrently.
- Before dispatching, release anything the root holds that a worker will need: tunnels, ports, database sessions.
- One `gh pr merge` per Bash call, run from the repository the PR belongs to.
- A notification from a worker whose lane has already landed carries no new state; ignore it.

## Work with the owner

- Interrupt only for what the brief's stop list names. Everything else proceeds and is reported on the ticket.
- Do not ask for a decision on an unmeasured fact. Run or request the probe first, then ask once.
- When asking: plain words first and the internal name once in parentheses; cause, effect, what it means for them, in that order; say how each claim is known (measured, read in the code, inferred); options with consequences, one recommendation with a one-line reason, and what happens if they do nothing. Before sending: would a sharp colleague from another team follow this without opening the code?
- When the owner challenges a fact, measure before defending.
- An `Ops:` step goes to the owner as a complete copy-paste block: profile, flags, absolute path, MFA prompt count, expected output, timing constraint. They paste the output; you verify read-only and record.
- Write the owner's answer to the ticket and to the map's Decisions so far before acting on it.

## Report and close

- Print the lane table (ticket, phase, head SHA, gate, blocker, next) after a lane changes state, not otherwise. When one cell changed, say which.
- A sitting ends when the owner says so, not when you run out of autonomous work.
- Close: a state comment on every touched ticket; a closing comment on the map with the frontier, in-flight SHAs and what is waiting on whom; the ground-truth document's unknowns register updated for anything resolved. Nothing lives only in chat.
- Worktrees are disposable once their work lands. Remove a lane, probe or reviewer worktree when its PR merges; at retirement sweep the rest with `scripts/campaign-worktree-sweep <repo> <base> remove` (clean tree and merged head only), leaving the root's own worktree for last and never touching a dirty tree or another harness's worktrees.
- When context is about to compact, give the owner the compaction note that preserves roles, owner rules, lane state and the hook rules.
