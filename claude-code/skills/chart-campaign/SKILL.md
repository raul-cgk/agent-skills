---
name: chart-campaign
description: Turn a large, foggy engineering effort into a campaign another session can execute: a measured ground-truth document, a map issue with typed sub-issues (Decide/Lane/Ops) wired by blocked-by links, an operating brief, and a kickoff prompt. Use when work is bigger than one session and the owner wants to run it as a root session with subagents. Not for a single bounded change (use to-issues) or for routing an existing queue (use github-triage).
argument-hint: "<effort, or an existing state document / map issue to extend>"
disable-model-invocation: true
---

# Chart a campaign

Outcome: a fresh root session can advance the work from the map and the brief alone, and the owner is pulled in only for decisions that change what gets built.

## 1. Establish ground truth

Skip only when a current, measured state document already exists and the owner names it.

- Measure the system as it is: what runs, what data exists, what is configured, where the relevant logic lives. Distinguish "configured to run" from "actually ran".
- Every claim carries its source: `file:line`, a query and its result, or an invocation and its response. "Appears to" or "should" is an unknown, not a finding.
- Record what could not be determined in an unknowns register: why it matters and the cheapest way to resolve it (a query, a probe, a person).
- Propose no solutions and fix nothing in this step. Record an obvious defect as a finding.
- Write the document under `docs/working/` (or the repo's equivalent) and stop for the owner to read it before charting.

## 2. Fix the destination and the edges

- Name the destination as an observable end state, one or two lines, with the checks that prove it. Do not chart while it is fuzzy; ask.
- Name what is out of scope with one line each saying why. Scope, not sharpness, puts work here.
- Adopt existing open issues that already belong on the route instead of duplicating them.

## 3. Cut tickets, breadth-first

Fan out across the whole space before going deep on any thread. Type every ticket by who acts, in the title prefix:

- `Decide:` a question the owner must answer. Body: the question with the measured numbers; two to four options in a table with consequences and cost; one recommendation with a one-line reason; what happens if nobody decides; what it unblocks.
- `Lane:` a code change whose contract is settled. Body: goal; probe-first when it rests on an unknown; contract with what changes where, citing `file:line` you read in this session; done-when check with its expected result; boundaries; where it stops if the owner must land it.
- `Ops:` a step only the owner can run. Body: exact commands with profiles, flags and absolute paths, ready to paste; constraints (timing, concurrency, safety); expected output; the read-only verification the root runs after; done-when.

Rules:
- A question you can state precisely becomes a ticket even if blocked. What you cannot phrase sharply stays under "Not yet specified"; do not pre-slice fog.
- Never ask the owner to decide on a fact nobody has measured. Put a probe in front of the decision.
- A `Lane:` contract states only facts verified in this session. Invented identifiers and remembered numbers are the most expensive failure here.
- Every map ends with one `Ops:` exit ticket, blocked by everything else: verify the destination's checks, record the after-state in the ground-truth document, remove the landed worktrees, archive the brief, close the map.
- Blocking uses the tracker's native relationship. Use only board fields and values that already exist; do not invent labels.

## 4. Write the map and the brief

- Map issue body from `templates/map.md`: Destination, Notes (ground truth pointer, ticket kinds, roles, owner-run boundaries, scheduling constraints), Decisions so far (empty), Not yet specified, Out of scope. The map is an index; detail lives in tickets.
- Operating brief from `templates/operating-brief.md`, saved as `docs/working/<campaign>-operating-brief.md` so the injection hook finds it. Fill the destination, ground-truth pointer, the owner's stop list and proceed list, campaign-specific rules, and the retirement step. Keep the generic sections; they are what survives compaction.
- Set the brief's `inject:until` date past the expected end of the campaign.
- Kickoff prompt from `templates/kickoff.md`.

## 5. Show, then publish

- Show the owner: the map body, the ticket list with kinds and blocking edges, the brief's owner-interaction section, and the kickoff prompt. Wait for approval.
- Publish: create the map, create tickets, wire blocking in a second pass (ids first), set board fields, land the brief through the repo's normal PR path.
- Read back every created body and relationship. Report what exists, the frontier as it stands, and the kickoff prompt to paste into a fresh session.

Stop there. Charting resolves nothing and implements nothing.
