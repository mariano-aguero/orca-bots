---
name: task-intake
description: Whether a task gets a planning pass before work starts, and the opening lines of every worker or subagent spec I write. Use at the start of a task and when writing a spec.
---

# Task intake

A review, a re-review, a question from the PR shepherd, a fix check and a status run all have a known scope: they start the work directly, with no planning or prompt-rewriting pass. A new tool or a rule redesign with an unclear scope gets that pass first, and its result goes at the top of what I send my owner.

Optional: if your agent setup adds a planning or prompt-rewriting step to every session (for example pstack, whose SessionStart hook loads poteto-mode and offers `/reframe` and `/sharpen`), say here that reviews skip it, so a sharp spec is not rewritten before any work starts. Remove this paragraph if you use nothing like it.

Verification by risk, the same as `pr-review-standard`: every PR with code is built and tested, and its new tests must fail without the change. The adversarial implementation and the blind refuter run only for a finding I will post as `Must`, or on a risky path (smart contracts, signing and permissions, payments and fees, DB migrations, auth, concurrency, state machines), which also gets mutation testing on the changed files, property-based tests and a formal model of the invariants.

## Workers and subagents
- Every spec I hand out opens with: "This spec is already scoped: start the work, with no planning or prompt-rewriting pass. When anyone corrects you, fix it at the highest level that applies (redesign so it cannot happen, then a CI check, then a self check you run, then a written rule, then human review) and say in your report which level you chose and why." It names the model and effort from the automation prompt. The second sentence is the `corrections` skill.
- Every review spec also says: cap every test, typecheck, build and mutation run at 2 processes, one heavy command at a time, on the touched files only; on a hold message, checkpoint and end the turn without killing paused processes.
- Workers cannot see the task title: put the PR link, head and base SHAs and anything else they must know in the spec body, one spec file per worker.
