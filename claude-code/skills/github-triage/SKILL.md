---
name: "github-triage"
description: "Read-only routing of a scoped GitHub issue or pull-request queue. Use for filters, milestones, backlogs, or mixed intake when a maintainer needs the current disposition and next step for each item. Do not use for direct implementation, issue authoring, full code review, prioritization, or tracker administration."
argument-hint: "<issues-prs-repo-filter-or-milestone>"
model: "sonnet"
effort: "medium"
---

# GitHub Triage

Route the requested queue by what the current evidence supports. Identify the next disposition for each item without authoring, executing, reviewing, prioritizing, or changing GitHub state.

## Bound the queue

- Use explicit items, filters, milestones, or repositories when supplied; otherwise use the current repository.
- Never broaden scope silently.
- Inventory the requested scope and report what you inspected and skipped.
- If the requested queue is empty, report that coverage and stop without manufacturing work.

## Establish current reality

- Identify whether each item is an issue, pull request, review request, question or support request, security report, or report for another repository.
- Read the body, material comments, current state, and linked issues or pull requests. Treat labels, assignees, milestones, age, and project status as signals rather than conclusions.
- Inspect repository rules, templates, code, history, CI, or dependencies only when the result can change the route.
- Separate claims in the item from facts you verified. Resolve cheap read-only checks before routing an item to further investigation.
- Do not treat inactivity alone as proof that work is obsolete.

## Choose a disposition

- `ACT` — the next operation is clear and no material fact or owner decision is missing. Name the operation in plain language. This disposition does not itself authorize execution; note any permission or owner-run dependency separately.
- `INVESTIGATE` — a material factual question remains that an agent or reporter can resolve. Name the cheapest evidence that would distinguish the next route.
- `OWNER` — a product, architecture, priority, tradeoff, access, or irreversible-authority decision is required. State one exact question and why an agent cannot answer it safely.
- `DEFER` — the item remains valid but should intentionally not be acted on now. Give the reason and a concrete revisit condition.
- `CLOSE_OR_REDIRECT` — the item is completed, duplicate, superseded, invalid, spam, or in the wrong venue. Name the canonical item or destination when one exists.

For a pull request, use `ACT` with a review next step only when the PR is open, ready for review, its current head can be identified, and no known author action already blocks review. The review operation, not triage, binds the exact candidate SHA. Route questions, support requests, security reports, and misplaced reports to the repository's documented venue when available.

When an accepted outcome is settled but lacks a durable implementation issue, use `ACT` with issue shaping as the next operation. Use `INVESTIGATE` only when a missing fact can change what should happen.

## Stop and report

- Stop after routing. Do not rewrite issues, shape implementation work, perform code review, plan delivery, comment, label, assign, close, transfer, merge, or change project state.
- Route accepted but poorly shaped implementation work to the repository's issue-authoring mechanism. Route an actionable review request to code review.
- Lead each item with its URL. Keep the report scannable and omit non-applicable fields.

```text
Coverage: <scope inspected; anything skipped>

<url> — <ACT | INVESTIGATE | OWNER | DEFER | CLOSE_OR_REDIRECT>: <recommended next step>
Evidence: <current fact that determines the route>
<Missing fact | Owner question | Revisit condition | Canonical item/destination>: <only when applicable>
```
