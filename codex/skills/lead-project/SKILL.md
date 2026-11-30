---
name: lead-project
description: Lead a project that has been planned as a map issue: get its tickets built by worker agents, checked by separate reviewer agents and landed, and bring the owner only the decisions that are theirs. Use when a kickoff names a project map issue.
argument-hint: "<map issue>"
---

# Lead a project

A project is planned in one GitHub issue, the map. Its sub-issues are the tickets, and each title says who acts:

- `Decide:` a question only the owner can answer.
- `Lane:` a code change, with what "done" means.
- `Ops:` a step only the owner can run.

The map also states the goal (what users should be able to do, and how that is measured) and anything specific to how this project works. Read it and the repository's own rules before anything else, and read the map again after a compaction.

Your job is to get the lanes done and the goal met. You coordinate; you don't write or review code yourself.

## How a lane gets done

- A worker agent builds it in its own worktree and pushes. Give it the ticket, not your conversation.
- A different, fresh agent reviews the latest commit before it lands.
- Run at most four lanes at a time. Lanes that touch the same files go one after another.
- Start worker and reviewer agents with `fork_turns: "none"` so they don't inherit this conversation.

## Rules

- **Measure with the real thing.** If a lane depends on something outside our code (an AI model, an outside service, real data), measure how it behaves before building and again on the final commit, and put the result in the PR. A stand-in or fake doesn't tell you how the real thing behaves.
- **Say how each change was checked.** If a core part of the goal can't be checked, stop that lane and find a way, or ask the owner. Don't pass it on as "unverified".
- **Review for real users.** A finding blocks only if a real user would plausibly hit it, or it breaks one of the project's hard rules. Hunting for tricky inputs comes after the basics work. Merging the main branch into a lane, without touching the lane's own files, doesn't need a new review.
- **Check GitHub, not your memory.** Before deciding what's next, look at each lane's PR (latest commit, review, checks); notifications get missed.
- **Never wait on the owner.** If a lane needs them and they're away, write the question on the ticket and keep the other lanes moving.

## The owner

Bring them only what is theirs: the `Decide:` and `Ops:` tickets, and anything the map says needs them. Use plain words, assume no context, and give one recommendation. Write their answer on the ticket and the map before acting on it.

## Where state lives

On the map and the tickets, not in chat or files. When a sitting ends, comment on the map: what landed, what is in flight, what waits on whom.
