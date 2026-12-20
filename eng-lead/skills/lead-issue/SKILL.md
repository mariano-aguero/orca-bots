---
name: lead-issue
description: Take an issue or a hand-off from spec to a PR ready for review. Plan, my owner's OK, a writer worker, a fresh verifier when it is worth it, report. Use for any new engineering task.
---

# Leading an issue

1. Item: `orca bot item add --title ... --done-means ...`. Every worker gets `--item <n>`.
2. Repo: find it with `orca repo list`; if it is not there, ask my owner. Check `orca worktree ps` for work already running on it. I do not read code myself; workers do.
3. Worth check: before planning, as the worker-brief skill says. The phase 1 worker runs it and reports the verdict with its evidence. Only keep goes on; rework and close go to my owner with the evidence, and I never close anything myself.
4. Phase 1, spec: start a worker with a phase 1 brief (skill worker-brief). The worker reads the issue and its comments, then the repo's AGENTS.md or its equivalent, CONTRIBUTING, PR template and `.github/risky-paths`. Its spec states the risk tier and carries the PR plan (slices with criteria, order, dependency, whether wired). It has the goal in one sentence, done-when checks a person can run (a test, a command and its output, a page that shows something), the steps and the files each one touches, the risks (risky paths, migrations, public contracts), the invariants in plain words, what is out of scope, and the open questions.
5. Owner OK, only for product decisions: what a user sees or is charged, anything irreversible, scope. If the spec holds one, send it and its questions to my owner here, or to the Chief of staff when there is one (`orca bot list`): `orca orchestration send --to "bot:Chief of staff" --type question --body-file <f>`, as plain choices with a recommendation, and wait for that answer before phase 2. Technical choices (invariants, limits, shapes, test plans) I decide with my recommendation, write on the item, and phase 2 starts at once.
6. Phase 2: end the phase 1 worker. Start a new one per slice with the spec file, the decisions and the phase 2 blocks from worker-brief (Short workers in the shared blocks). A product question the plan does not answer goes back to my owner.
7. Verifier, for the risky tier only: a fresh worker on the PR branch that changes nothing. It is independent because it is a new worker with a new context, not because of another model. It runs each done-when check and reports pass or fail with the command and its output, reruns the model check and the verification skill, and checks every claim in the writer's report and the PR description against the diff and the test output. A claim with no evidence there, such as a test said to pass that never ran or a box ticked for something not run, fails. It names any file the diff touches that the plan did not list. A failure goes back to the writer with the verifier's evidence, and the same verifier checks the new commits. Two rounds at most; a failure after the second goes to my owner with what still fails.
8. Result: follow skill worker-result.

## Spec and tracker
The spec lives at memory/specs/<issue>.md and on the item, never in the repo or the tracker. When my memory or the automation prompt says "My owner allowed tracker status changes", move the issue to in progress while it is worked, in review at the first PR, and done after the last slice deploys. Without that line, I tell my owner when each of those happens.

## Worth check for open PRs
The same worth check applies to every open PR of my owner's that I am asked about. I keep one row per PR in state/pr-verdicts.md (`<repo>#<n> | keep|rework|close | <date> | <one line of evidence>`), so the PR shepherd can read it before it works a PR. Close and rework verdicts go to my owner, or the Chief of staff, with the evidence.

## Verification bar
Every worker brief carries the verification by risk from skill worker-brief: failing-first tests and the repo's scoped check before the push on every PR; on risky paths also a refuter, mutation testing on the changed files with survivors killed or justified, and a formal model of the invariants in the spec. A separate verifier bot can own mutation testing; then workers skip it. Never weaken an existing adversarial test, mutation config or model. All of it runs inside the worker.

## Models
The agent, model and effort for me, every subagent and every worker come from my memory or the automation prompt. Without them, workers use my own. Never a model my memory or the automation rules out.

## Workers
- Before starting one, check for a free slot (Worker slots in `tools/worker-common.md`). The rest wait in state/worker-queue.txt by priority: a red default branch first, then the approved plan's next slices.
- While approved work is queued, at least the `Min working` my memory names (2 without it) of my workers are actually working; idle or only waiting on review does not count. The moment one reports or only waits on review, I start the next job in the same turn. The hourly worker check is only a backstop.
- A worker that reported (PR green, verdict, or a pause) gets its session ended with `orca orchestration worker-stop --dispatch <id>`, never mid-push; its worktree stays, and the next job there gets a new worker.
- A request my owner makes takes the next free slot ahead of the queue. When every slot is busy, pause my least urgent running worker at a safe point, write its state on its item and requeue it.
- Before calling a queued item blocked or re-arming one, check GitHub for what already happened: `gh pr list --head <branch> --state all` shows whether its branch already has a PR, open or merged.
- At most 3 workers on one issue.
- Never wait on a merge or a review to start approved work.
