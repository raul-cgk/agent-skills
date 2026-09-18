Index only. Detail lives in the tickets (sub-issues) and in the ground-truth document. How we work: [`docs/working/<campaign>-operating-brief.md`](<link>).

## Destination

<One or two lines: the observable end state and the checks that prove it.>

## Notes

- Ground truth: [`docs/working/<state document>.md`](<link>). Findings are measured; a new question becomes a `Decide:` ticket and is never settled silently.
- Ticket kinds by title prefix: `Decide:` a question · `Lane:` a code contract · `Ops:` an owner-run step. Frontier = open, unblocked (no open "blocked by"), unassigned sub-issues. Claim by assigning.
- Root session never implements; one worker per lane in its own worktree branched from `<base branch>` at a pinned SHA; one fresh reviewer per candidate commit; merge requires `Review verdict: APPROVE <sha>` on the head commit.
- Owner-run: <migrations, data changes, anything with ongoing cost, anything on prod, invocations against client systems, ...>.
- Scheduling: <windows to avoid, concurrency limits, external dependencies>.
- <Cross-repo rule when the campaign spans repositories: which lands first, what the other consumes.>

## Decisions so far

<!-- one line per resolved ticket: **#N resolved (date, option):** gist, SHA/PR when landed -->

## Not yet specified

<!-- in-scope questions you cannot yet phrase sharply enough to ticket -->

## Out of scope

<!-- work ruled beyond the destination, one line each saying why -->
