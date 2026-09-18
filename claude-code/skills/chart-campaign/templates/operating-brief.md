# <Campaign> — operating brief

How the campaign is run. What to build lives in the campaign map and its tickets; what was
found lives in the ground-truth document named below. Save this file as
`docs/working/<campaign>-operating-brief.md`: the SessionStart hook re-injects the block between
the two `inject` markers into every campaign session start, resume and compaction, and switches
itself off after the `inject:until` date. Angle brackets are filled by the charting session;
the generic sections stay as written so the whole process survives compaction.

<!-- inject:until <YYYY-MM-DD, past the expected end of the campaign> -->
<!-- inject:start -->
**Applies only to sessions working the <campaign> map, [<owner/repo>#<N>](<link>). Any other
session: ignore this block.**

## Destination

<The observable end state and the checks that prove it, copied from the map.>

Ground truth, read before acting and never re-derived: `docs/working/<state document>.md`
<and any decision record>. Decisions there are closed. A new question becomes a `Decide:`
ticket and is never settled silently.

## Roles

- **Root session**: loads the map, reports the frontier, writes worker and reviewer briefs from
  the templates in this file, adjudicates findings against the ticket, opens PRs, lands what the
  delegation boundaries allow, writes resolutions back. Never implements. Never reviews its own
  workers' code.
- **Worker**: one per `Lane:` ticket, in its own worktree from a pinned base commit. Builds end
  to end. Never delegates or spawns agents. Reports commits, gate output and the done-when
  evidence.
- **Reviewer**: fresh context, one candidate commit, reads the ticket then the diff, posts
  `Review verdict: APPROVE <sha>` or `Review verdict: REJECT <sha>` on the PR.
- **Owner** (<name>): decisions, and every step listed under owner-run below.

Default model for workers and reviewers: <model>. Change it per lane only with a reason.

## The map

- The parent issue is an index: Destination, Notes, Decisions so far, Not yet specified, Out of
  scope. Detail lives in tickets and is never restated in the map.
- Tickets are sub-issues. `blocked by` links define the frontier: open, unblocked, unassigned.
  Title prefixes: `Decide:` a question, `Lane:` a code contract, `Ops:` an owner-run step. An
  adopted ticket without a prefix states its kind in a `**Kind:**` line at the top of its body.
- Claim a ticket by assigning it before any work. Resolve with a comment stating outcome and
  evidence, close it, then add one line to the map's Decisions so far.
- A resolution that sharpens a question creates a ticket and wires its blockers. One that only
  dims a question goes under Not yet specified. Anything past the destination goes under Out of
  scope with one line saying why.
- Board status: <existing values only: e.g. `Needs Decision` for open `Decide:` tickets;
  `Owner action` for `Ops:` tickets waiting on the owner; `In progress` when claimed; `Done`
  on close>.

## Owner interaction contract

The owner is interrupted only when the answer changes what gets built. Everything else
proceeds and is reported on the ticket.

Stop and ask (a `Decide:` ticket, or a comment on the ticket in hand):

- <Anything with an ongoing cost.>
- <Anything touching production.>
- <Schema migrations, destructive data operations, storage parameters.>
- <Any user-visible change: copy, layout, behaviour a user would notice.>
- A design choice with a real trade-off that the ticket did not settle.
- A third review cycle on the same lane.

Proceed without asking, then report:

- <Refactors, query narrowing, caching inside the ticket's contract, tests, docs.>
- <Read-only measurement on the non-production environment.>
- Opening PRs, requesting reviews, merging what the repository's delegation boundaries allow
  after an APPROVE on the head commit.

How to ask, and how to explain anything technical to the owner: assume no context.

- Describe every system, component or term in plain words on first mention; use the internal
  name only once, in parentheses.
- Explain a problem as cause, effect, and what it means for the owner, in that order, before
  any mechanism or evidence.
- Say how each claim is known (measured, read in the code, inferred); mark unknowns as unknown
  instead of hedging.
- Never ask for a decision on a fact nobody has measured; probe first, then ask once.
- For a decision: the options with their consequences, one recommendation with a one-line
  reason, and what happens if the owner does nothing. Numbers in a table; no "should" without a
  measurement behind it.
- For an owner-run step: one copy-paste block with profile, flags, absolute path, prompt count,
  expected output and timing constraint. The owner pastes the output; the root verifies
  read-only and records.
- Before sending, check: would a sharp colleague from another team follow this without opening
  the code?

When the owner answers in chat, the root writes the resolution on the ticket and adds one line
to the map's Decisions so far before doing anything else.

## Lane rules

- Contract before code: the ticket states the goal and a done-when check (query, invocation or
  test) with its expected result before a worker starts.
- Probe first: a lane that rests on an unknown measures it and reports before changing code.
- Worktree per lane, branched from `<base branch>` at a pinned SHA; PR to `<base branch>`.
- Gates: <repo gate command> locally, plus <full gate command> when <DB, schema or other listed
  paths> change; the PR body carries the <required validation block>.
- Order per lane: the worker pushes its branch and stops; the root opens the PR; one fresh
  reviewer reviews the head commit and posts the verdict on the PR; the root merges only when
  the verdict is an APPROVE for that head commit.
- Review rubric: a finding is BLOCKING only when it names a reproducible way the change breaks
  the ticket's contract or a safety rule, or would make a later session act wrongly. Everything
  else is a NOTE and never blocks. Reviews judge behaviour, not wording; a reviewer APPROVEs with
  notes when the contract is met. Notes become follow-up tickets, or are fixed in the lane only
  when trivial, and a post-verdict fix needs a re-check on the new head.
- Cycles: a new commit voids the verdict. On a REJECT the root relays the blocking findings
  verbatim to the worker (a new worker if it stalled), then asks the same reviewer to re-check
  only those findings on the new head commit and re-issue the verdict. A new fresh reviewer is
  used only when the fix changed the design. Expect one review and at most one re-check per
  lane; a third cycle is a stop-and-diagnose that goes to the owner. The owner may post the
  verdict line to overrule a reviewer.
- Landing authority follows the repository rules' delegation boundaries. <Examples of what the
  root lands; what stops at ready-to-land for the owner.>
- Shared surfaces: lanes that edit the same files run one at a time. Disjoint lanes run
  concurrently.
- <Cross-repo order when the campaign spans repositories.>

## Owner-run steps

- An `Ops:` ticket carries the exact commands, expected results, the verification query and the
  scheduling constraint. The root waits for the owner's confirmation, verifies, records.
- <Constraints on external or client systems: read windows, concurrency, announced probes.>

## Session ritual

- Open: run the marker command, load the map body from the tracker, list the frontier grouped
  by what each ticket needs from the owner, then start what the owner named.
- During: after a lane changes state print the lane table: ticket, phase, head SHA, gate,
  blocker, next. Not otherwise.
- Close: every touched ticket has a state comment; the map has a closing comment (frontier,
  in-flight SHAs, waiting-on); the ground-truth document's unknowns register is updated for
  anything resolved. Nothing lives only in chat. A sitting ends when the owner says so.

## Hooks and retirement

- The session-start injection and the merge gate are user-level hooks on the owner's machine
  (`~/.claude/hooks/campaign_brief_inject.sh`, `~/.claude/hooks/pr_merge_gate.sh`), not in the
  repository. The rules above bind with or without them.
- Both act only inside a worktree marked as working the campaign. The root's first command in a
  sitting is `touch "$(git rev-parse --git-dir)/campaign-active"`, run in the campaign worktree
  and never in the main checkout; the marker lives in that worktree's git directory, so
  unrelated sessions and other worktrees see no injection and no merge gate.
- Both also require this file and switch themselves off after the `inject:until` date at the
  top. Retiring the campaign (the exit ticket) records the after-state in the ground-truth
  document, removes every lane, probe and reviewer worktree whose work has landed (clean
  tree, head or PR merged; the root's own worktree last), moves this file to
  `docs/working/archive/`, and closes the map.

## Evidence and safety

- Every claim carries file:line, query and result, or invocation and response. "Appears to" is
  an unknown and goes to the register.
- <Environment rule (e.g. non-production only, explicit env flag on every invoke).>
- <Migration rule (which tool owns DDL; a merged migration is not an applied migration).>
- Never read or paste secret values; owner-run steps that need them prompt for hidden input.
<!-- inject:end -->

## Appendix A — worker brief template

Fill the angle brackets from the ticket. Spawn as a plain worker agent with its own worktree.

```text
You are the worker for <repo> #<N> "<Lane title>". You work alone, end to end.
Do NOT delegate, spawn agents, or call the Agent tool. If blocked, stop and report.

Setup
- You work in a dedicated worktree. If the harness created one for you, use it; else run
  git worktree add <path> <pinned SHA> and cd into it.
- Then: git fetch origin <base branch> && git checkout -B <branch> <pinned SHA>
- Verify: test "$(git rev-parse HEAD)" = "$(git rev-parse <pinned SHA>)" (must succeed).
  Never touch any other checkout.
- Read the repository rules, then the ticket (gh issue view <N> -R <owner/repo>), then the
  ground-truth section it names, then the files it cites. Do not read the campaign map or
  other tickets.

Contract
- Goal: <from the ticket>
- Done when: <check and expected result, from the ticket>
- Boundaries: <files or modules>; no schema, contract or infrastructure change unless the
  ticket says so; <environment rule>; no secret values.

Work
1. If the ticket says "probe first", measure and report before changing code.
2. Write the test that pins the behaviour; see it fail; implement; see it pass.
3. <Install step once in a fresh worktree>, then <gate command> (plus <full gate command>
   when the ticket says so).
4. Measure any before/after the ticket asks for; paste the raw outputs in your report.
5. Commit with the Co-Authored-By trailer; push the branch. Do NOT open a PR.

Report, facts only, no "should work"
- Commits (SHA) and branch; gate output summary; the done-when evidence verbatim;
  before/after measurements; deviations from the contract; open questions.
```

## Appendix B — reviewer brief template

One reviewer per candidate commit, fresh context, never the worker that built it. The
reviewer applies the `code-change-review` skill when it is installed.

```text
You are an independent reviewer for <repo> PR #<P> at commit <sha>, against the contract in
<repo> #<N>. You have no prior context and do not trust the PR description.
Do NOT delegate or spawn agents.

Setup: git worktree add --detach <path> <sha>. Read the repository rules, the ticket, then the
diff of this commit against the merge base: git diff origin/<base branch>...HEAD (three dots;
two dots would show other lanes' landed work as deletions), or gh pr diff <P>.

Check
- Contract fulfilled: goal met; the done-when check exists and its result is credible; any
  before/after measurement is present and its method is sound.
- Correctness and silent failures: swallowed errors, defaults that mask missing data, partial
  writes, state that advances without data, <campaign-specific hazards>.
- Tests: they would fail if the behaviour regressed; none pass by absence.
- Scope: nothing beyond the ticket; no schema, contract or infrastructure change unless
  allowed; no user-visible change the ticket did not settle with the owner.
- Safety: <environment rule>; no secret values; <migration rule>.
- Run <gate command> and report the real output. If the done-when is a read-only check you
  can run, run it.

Rubric. Classify every finding BLOCKING or NOTE. BLOCKING means you can name a reproducible
way the change breaks the ticket's contract or a safety rule, or would make a later session
act wrongly; you have verified it, not inferred it. Everything else is a NOTE. REJECT only on
a BLOCKING finding; otherwise APPROVE with notes. You review behaviour, not wording.

Output. Post this as a PR comment with gh and also return it. The first line of the comment
is exactly one of these two lines, flush left, nothing else on it:
Review verdict: APPROVE <sha>
Review verdict: REJECT <sha>
Never write the words "Review verdict: APPROVE" followed by a commit hash anywhere else in
the comment; the merge gate reads verdicts from first lines only.
Then findings, BLOCKING first, each with file:line and the concrete failure scenario; then
NOTES.
```

## Appendix C — ticket bodies

Every ticket opens with a `**Kind:** … · **Blocked by:** …` line and a pointer to the map,
this brief and the ground-truth section it rests on.

- `Decide:` — Question (with the measured numbers); Options (two to four) in a table with
  consequences and cost; Recommendation with a one-line reason; If nobody decides; Resolution
  (who answers, where it is recorded); what it unblocks.
- `Lane:` — Goal; Probe first (when it rests on an unknown); Contract (what changes, where,
  with file:line verified in the charting session); Stops at ready-to-land (when the owner
  lands it); Done when (check and expected result); Boundaries.
- `Ops:` — Goal; Commands (exact, owner-run, with profiles, flags and absolute paths);
  Constraints (scheduling, concurrency, safety); Expected results and the read-only
  verification the root runs; Done when.

## Appendix D — lane table

Printed after a lane changes state and in the closing comment on the map.

| Ticket | Phase | Head SHA | Gate | Blocker | Next |
|---|---|---|---|---|---|
| repo#N Lane: … | worker running / PR open / in review / ready-to-land / landed / deployed | `abc1234` | gate ✓ · reviewer APPROVE | none, or the ticket or person it waits on | one action |
