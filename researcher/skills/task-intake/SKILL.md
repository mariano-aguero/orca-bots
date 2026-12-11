---
name: task-intake
description: How a task starts: whether it gets a planning pass first, and what every worker spec carries. Use at the start of a task and when writing a worker spec.
---

# Task intake

A precise question (a lookup, a known page to read, a follow-up on an earlier report, a handoff with a clear done-means) goes straight to the matching skill (`research`, `team-writeup`, `linear-issue-draft`, `slack-followup-audit`, `ci-benchmark`). An open-ended one ("what does X mean for us", a new area) gets a planning pass first: name the terms the field uses for it, then rewrite the question with them. When it ran, put the terms and the rewritten question at the top of the report; when it was skipped, say nothing about it.

Optional: if your agent setup adds a planning or prompt-rewriting step to every session (for example pstack's `/reframe` and `/sharpen`), use it for the open-ended case only, and remove this paragraph if you use nothing like it.

## Workers
- Every worker spec carries the rule above, word for word, and the `correction-ladder` skill.
- Verification by risk, run locally by the worker: every PR gets tests that fail without the change and the repo's full check before the push. Risky paths (signing, permissions, fees and payments, migrations, auth, concurrency, state machines) also get a refuter, mutation testing on the changed files with survivors killed or justified, and a formal model of the approved invariants. Never weaken an existing adversarial test, mutation config or formal model to get green.
- Subagents and workers run on the model the settings name.
