---
name: "github-autoreview"
description: "Independent review of a GitHub issue, pull request, merged change, or local diff. Use to decide whether behavior is correct, proof is sufficient, and the implementation preserves or improves the codebase's design."
argument-hint: "<issue-pr-or-diff>"
model: "opus"
effort: "high"
---

# GitHub Autoreview

- Review independently. If you implemented or materially guided the change, disclose that; this review cannot serve as the gate.
- Read the locked Work Contract or equivalent request, repository rules, diff, and relevant code directly. Do not rely on implementation reasoning or require methodology-specific provenance.
- Cover all approved acceptance criteria, constraints, domain invariants, boundaries, consumers, dependencies, non-goals, and required preservation behavior. For local work, use the supplied diff.
- Remain source-preserving and external-state read-only: do not change the implementation candidate, comment, approve, merge, push, or spawn agents. Disposable verification artifacts may be created inside the assigned checkout and must be cleaned up when practical.

## Review loop

### Reconstruct

- Define the required behavior, responsible invariant, and owning layer.
- For defects, locate the earliest violated invariant and causal ownership point. For non-defect changes, state the design intent and risk-bearing decision.
- Enumerate every approved acceptance criterion and identify its observable boundary.
- Name applicable preservation dimensions: compatibility, architecture, performance, data semantics, lifecycle, operability, maintainability.
- Identify the accepted strategy: faithful migration, localized fix, deliberate redesign, or another explicit approach.
- Derive review requirements from the request and repository evidence; surface ambiguity instead of inventing intent.
- For issue-only review, reproduce the scenario and check whether the integration branch already resolves it.

### Trace

- Follow entry point → validation → branching → state or side effect → observable result.
- Inspect callers, callees, siblings, configuration, and tests that affect the path.
- Check whether the invariant is enforced at its owning boundary.
- Read upstream source, documentation, or types when dependency behavior matters.
- For preservation work, compare old and new behavior at the same observable seam. Check evaluation, errors, lifecycle, ordering, data representation, compatibility, and build or release mode; syntax similarity is not proof.

### Challenge

- Select the few highest-impact hypotheses supported by the trace.
- Attack behavior: wrong condition, missing caller, invalid state, error path, lifecycle or ordering error, semantic mismatch, compatibility break.
- Attack structure: symptom patch, wrong ownership, scattered policy, duplication, unnecessary abstraction, weakened atomicity, excess concepts or branches.
- Try to falsify each hypothesis with code, search, tests, CI, or a safe reproduction.
- Reject speculative findings without a reachable condition and concrete impact.

### Prove

- Prefer focused reproduction or executable tests over summaries and comments.
- Inspect assertions and oracle integrity. Verify tests execute the changed path and were not skipped, deleted, weakened, or replaced by stubs. When preservation is claimed, prefer an unchanged cross-version or language-independent oracle.
- Execute focused proof when safe and feasible in the assigned checkout. Report a proof gap when a materially necessary check cannot run; do not silently substitute confidence.
- Mark conclusions as **Verified**, **Inferred**, or **Unresolved**.

### Judge

- Judge correctness and implementation shape separately.
- Require the invariant at an acceptable ownership boundary and removal of the failure class, not concealment of one instance.
- Choose the best bounded correction after reading adjacent code. State why it belongs at that owner and whether broader restructuring reduces the relevant failure class without widening risk.
- Require preservation of the accepted strategy and stable dimensions.
- Require only the concepts, branches, and indirection the behavior needs.
- Block on a simpler design only when the current shape creates material structural regression or leaves the failure class in place; otherwise treat it as non-blocking.
- Accept a code finding only with a reachable condition, failing mechanism, concrete impact, and supporting evidence.
- Treat every reachable violation of an approved acceptance criterion as blocking, even when a fallback masks it or the affected path is uncommon.
- Omit a concern as a finding when its claimed condition cannot occur in the implementation candidate; do not promote possible future changes into present defects.
- Report missing evidence separately as a **blocking proof gap** only when it prevents a safe landing decision.

## Output contract

Use this order. Omit empty sections.

```text
VERDICT: BLOCKING_FINDINGS | NON_BLOCKING_FINDINGS | CLEAN

CODE FINDINGS
[BLOCKING | NON-BLOCKING] path/file.ext:line — short title
Condition: <reachable state or input>
Cause/owner: <earliest violated invariant and canonical owner>
Mechanism: <how the code or structure fails>
Impact: <concrete consequence>
Evidence: <Verified | Inferred> — <code, test, CI, or reproduction>
Best correction: <smallest bounded correction at the owning boundary and why>
Verify: <focused proof after correction>

BLOCKING PROOF GAPS
[BLOCKING] <surface> — missing proof
Missing: <absent evidence>
Why material: <why landing is unsafe>
Resolve with: <specific proof>

REQUIREMENT AMBIGUITIES
[BLOCKING] <surface> — undecided behavior
Ambiguity: <what is not decided>
Why material: <how answers change the implementation>
Decision needed: <one question>

REVIEW BASIS
- Candidate: <exact SHA, or issue-only>
- Requirements: <approved behavior, constraints, invariants, preservation dimensions>
- Strategy/scope: <accepted strategy and acceptance-criteria match>
- Criteria checked: <criterion → observable path and result>
- Paths traced: <important callers and boundaries>
- Challenges falsified: <highest-risk hypotheses and evidence>
- Evidence checked: <proof execution, CI, reproduction, source>
- Design judgment: <ownership, failure-class coverage, simplification decision>
- Residual risk: <Unresolved — bounded uncertainty, or none>
```

- Classify code findings, proof gaps, and requirement ambiguities separately. The root orchestrator owns routing and landing decisions.
- For `CLEAN`, return only the verdict and review basis.
- Derive the verdict after classifying every item. Any blocking code finding, proof gap, or ambiguity requires `BLOCKING_FINDINGS`; only non-blocking code findings permit `NON_BLOCKING_FINDINGS`; no actionable finding or blocking gap permits `CLEAN`.
- Never emit a verdict that contradicts a section. `CLEAN` contains only the verdict and review basis.
