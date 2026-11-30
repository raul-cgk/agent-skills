---
name: plan-project
description: Plan a large piece of work as a map issue that a lead session can run: measure where things stand, set the goal, and split the work into tickets. Use when work is bigger than one session. Not for a single bounded change (use to-issues).
argument-hint: "<the work to plan>"
disable-model-invocation: true
---

# Plan a project

The result is one GitHub issue, the map, that a fresh lead session (the `lead-project` skill) can run from without this conversation. The map holds:

- the goal: what users should be able to do, how well, and how that is measured;
- the tickets, as sub-issues linked by "blocked by": `Decide:` a question for the owner, `Lane:` a code change, `Ops:` a step only the owner can run;
- anything about how this project works that the repository's rules don't already say, such as how agents reach a real AI model or what must never break;
- decisions so far, and questions waiting on the owner.

## Steps

1. Find out where things stand by measuring, not assuming. Note what you couldn't find out, including how any outside system (an AI model, a service, real data) actually behaves; those are measured first.
2. Write the goal as what users can do and how well, for example "each basic job right 9 times in 10 with the real model", not an absolute like "never wrong".
3. Split the work into tickets. Each lane says what changes and how "done" will be checked. Don't ask the owner to decide something nobody has measured.
4. Show the owner the map and the tickets. Once they approve, create them, and give them a few-line kickoff in chat for the lead session.

Save nothing as files; it all lives in the issues.
