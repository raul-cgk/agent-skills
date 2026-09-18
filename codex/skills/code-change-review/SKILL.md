---
name: "code-change-review"
description: "Review a complete code change for material correctness, design, test, and preservation problems. Use for pull requests, branches, commits, local diffs, or post-merge review."
argument-hint: "<change-or-diff>"
---

# Code Change Review

Find material defects and design regressions in the complete change. Review the engineering decision and its system effects, not just edited lines. Avoid unsupported findings and perfectionism.

## Frame the change

- Reconstruct the problem, intended observable behavior, comparison base, and settled constraints from the request and repository.
- Read the complete change. Separate functional work from moves, generated output, and unrelated edits.
- Ask whether the implementation solves the underlying problem, matches the accepted scope, and belongs at the chosen boundary.
- Do not relitigate a settled design merely because another valid approach exists.

## Model the affected system

- Identify the governing behavior, invariant, ownership boundary, or source of truth.
- Trace the material path far enough to establish consequences: inputs, validation, transformations, state, side effects, interfaces, and consumers through to the observable result.
- Inspect callers, configuration, dependencies, persisted data, and compatibility surfaces when they can change that result.
- If material behavior cannot be established from reasonable repository evidence, report the review limit instead of guessing.

## Follow the risks

- Spend depth in proportion to consequence. Inspect realistic success, boundary, and failure paths.
- For stateful or distributed behavior, consider partial failure, retries, duplicate delivery, idempotency, cancellation, stale state, cleanup, rollback, and recovery when applicable.
- For concurrency, establish ownership and ordering guarantees.
- For interfaces or migrations, inspect affected consumers, mixed-version behavior, reversibility, and final cleanup.
- Consider performance, resource growth, observability, security, privacy, accessibility, and other specialist properties only when the changed surface makes them material. State the specialist proof needed when general review cannot establish them.

## Judge behavior and design

- Check behavior against requirements, relevant invariants, user and developer consequences, and the accepted strategy.
- When a defect exists, locate the earliest relevant failure when it changes the diagnosis or correction, and determine whether the implementation removes the failure class or merely hides one instance.
- Separately assess whether the change duplicates policy, creates competing representations, scatters special cases, bypasses repository-native helpers or ownership boundaries, makes invalid states easier to express, or adds unearned concepts, branches, coupling, and indirection.
- Prefer simpler structure, but report design problems only when they materially harm comprehension, modification safety, or code health—not because another design matches personal taste.

## Interrogate the proof

- Treat tests and measurements as arguments, not authority.
- Verify that they reach the representative production seam, establish relevant preconditions, and use an independent, discriminating oracle that would fail for the target defect.
- Reject proof that only exercises mocks, duplicates the implementation, or asserts tautologies.
- Choose evidence at the level where the behavior can actually fail. For preservation, compare old and new behavior at the same observable seam.
- For non-functional claims, verify that the baseline, workload, environment, and measurement support the conclusion.
- Treat opaque or fragile test design as production-code risk when it weakens future proof.

## Falsify and report

- Try to disprove each suspected issue using current code and contracts, focused execution, or a counterexample. Use history as supporting context, not authority.
- Report a finding only when it has a reachable trigger, concrete consequence, and evidence of a violated requirement, relevant invariant, compatibility expectation, or material code-health principle.
- Omit unrelated cleanup, hypothetical future inputs, and personal preference. Label useful but non-blocking improvements accordingly.
- Lead with findings ordered by severity. Include location, trigger, mechanism, impact, and evidence; add a bounded correction when it improves actionability.
- If no actionable finding remains, say so briefly.
- State material uncertainty, unreviewed surfaces, or specialist proof needed without presenting uncertainty as a defect.
