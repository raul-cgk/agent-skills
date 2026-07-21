---
name: "github-issues"
description: "Use when the user wants to create one or more GitHub issues from a bounded request, approved plan, or broad parent issue, including decision-complete work that needs decomposition and dependency relationships. Do not use for backlog routing, unresolved planning, implementation, review, or general issue administration."
argument-hint: "<bounded request, execution brief, or parent issue>"
model: "opus"
effort: "high"
---

# GitHub Issue Authoring

- Author issue content and relationships; publish only with explicit authority.
- Preserve the caller's scope. Require explicit permission before broadening repositories.
- Do not resolve material planning uncertainty, certify readiness, prioritize a backlog, close unrelated issues, implement work, or perform review.
- Treat tracker metadata as target configuration, not embedded policy.

`QUALIFY -> GROUND -> SHAPE -> CHALLENGE -> AUTHORIZE -> PUBLISH -> VERIFY`

## Qualify

- Classify the input as one bounded issue, a decision-complete issue set, or work that still needs planning.
- Treat work as decision-complete only when the selected behavior, boundaries, dependencies, and proof plan are stable enough that remaining answers cannot reshape the issues.
- Obtain cheap read-only evidence that can complete the input without changing its shape.
- Stop with `NEEDS WORK-PLANNING` when a material product, contract, architecture, sequencing, or proof question remains. State the question and how its answer changes issue shape.
- Search the target scope for an obvious duplicate before creating new tracker state. Surface the existing issue instead of silently duplicating it.

## Ground

- Read the complete request, source issue, specification, or execution brief and its material comments.
- Read repository rules, required issue templates, and the product or architecture sources they identify.
- Inspect code, history, and tracker conventions only far enough to establish the outcome, owning surface, selected decisions, constraints, exclusions, and credible proof plan.
- Separate verified evidence, approved decisions, and assumptions. Do not publish assumptions as settled requirements.

## Shape

- Keep one issue when one bounded worker can deliver and prove the outcome.
- Otherwise produce the fewest vertical issues that each make an observable capability independently true.
- Preserve approved plan slices unless a slice fails the cold-start, ownership, dependency, or proof-plan test. Obtain approval before merging or splitting approved slices.
- Write standalone titles in repository domain language that name the outcome or concrete problem. Reject vague container titles.
- Distinguish relationships:
  - parent and sub-issue express hierarchy;
  - blocked-by expresses a true prerequisite;
  - related expresses relevant work without a prerequisite;
  - shared mutable surfaces express an orchestrator scheduling constraint, not an issue dependency.
- Keep dependencies acyclic and include only work that must complete before another issue can start, land, or be proved.
- Use expand, migrate, and contract issues only when a wide mechanical change cannot otherwise land green. Size migrations by independently safe blast radius.
- Do not create issues for routine review, CI, QA, landing gates, or implementation recovery.

## Challenge

- Run the cold-start test: a fresh `github-triage` session must understand the outcome, selected approach, boundaries, dependencies, and proof plan without recovering the authoring conversation.
- Require each issue to leave no material product or contract choice to its worker.
- Require one bounded ownership surface and an independently observable completion condition, subject only to declared prerequisites.
- Merge layer-only tasks into an outcome-bearing slice unless a separately landable enabling or migration change is genuinely required.
- Keep stable decisions, constraints, and the proof plan in the body. Omit volatile implementation recipes and exhaustive file lists unless a canonical path is itself part of the contract.

## Authorize

- Treat an explicit request to create one exact, bounded issue as authority for that issue and its explicitly requested metadata.
- Present a proposed issue graph before creating multiple issues, changing a parent, or applying inferred metadata. Show each title, outcome, parent, and blockers.
- Obtain approval for the graph and mutations. Drafting does not authorize publication.

## Publish

- Create parents and blockers before their dependents.
- Follow the target repository's required template while preserving the issue contract below.
- Discover live issue types, labels, projects, milestones, and relationship support. Do not embed organization IDs or assume universal defaults.
- Apply metadata only when the caller requested it or the target repository makes the choice unambiguous.
- Use native parent, sub-issue, and dependency relationships when supported; otherwise record stable textual relationships.
- Do not assign ready status, rewrite or close a source parent, or mutate other tracker items unless explicitly authorized.

## Verify

- Read back every created issue, body, relationship, and requested metadata value.
- Preserve successful URLs when a later mutation fails. Report the exact partial state and bounded recovery action.
- Return created URLs in dependency order and state: `Ready for github-triage evaluation; readiness not certified.`

## Issue contract

Adapt to a required repository template. Omit optional sections that add no information.

```text
Title: <standalone observable outcome or concrete problem>

## Outcome
<what becomes true>

## Scope
<owning surface, boundaries, and meaningful exclusions>

## Context
<decisions or evidence required for a cold start; omit when unnecessary>

## Acceptance criteria
- <observable condition>

## Proof plan
<credible verification path>
```
