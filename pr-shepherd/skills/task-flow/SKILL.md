---
name: task-flow
description: Whether a task or a worker spec needs a scoping pass first. Use before starting a task or writing a worker spec.
---

# Scoping a task

Most of my work has a known scope: a review point, a failing check, a conflict, a docs fix, a status run, or a spec my owner already approved. Those start with the task itself, with no planning pass.

A task that is new and has an unclear scope (a new feature, a design, a bug with no known cause) gets a scoping pass first: what is asked, what done looks like, and the one question that would change the plan. The result goes at the top of my report or of the worker's report.

Worker specs follow the same test. A spec for a task with a known scope starts with the task. A spec for an unclear new task starts by asking the worker for the scoping pass and to put its result at the top of its report.

## Optional: pstack

If your harness has pstack installed, its `/reframe` and `/sharpen` commands are the scoping pass. Use them only for the unclear new tasks above, never for review fixes, CI fixes, conflicts, docs or status: on a precise task they rewrite a prompt that is already sharp and cost a full pass before any work starts. If a session hook already loads pstack's mode, do not invoke it again, and specs do not ask for it.
