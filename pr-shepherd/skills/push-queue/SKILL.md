---
name: push-queue
description: How many workers run at once, how jobs queue, and how pushes go when the machine is loaded. Use before starting a worker and before a push.
---

# Worker slots and pushes under load

## Slots
- Cap: the `Max workers` line of the automation prompt, 4 without it. When several bots on this machine start workers, the cap is shared by all of them.
- With `tools/slot-gate` from this repo installed, run it before every worker start and start only when it says yes (exit 0). Without it, count the live workers with `orca bot work list` (and the other bots' with `orca worktree ps`), and start only below the cap.
- Load: when the prompt has `Max load: <n>`, also check `uptime` and start only while the 1 minute load is under it.
- Never stop a running worker to get under the cap, and never stop one mid push or mid test run. A merged, closed or finished PR does not hold a slot.
- Above the cap, queue the job in state/worker-queue.txt by priority: a red default branch first, then review points from allowed reviewers, then the rest. A queue entry for a PR lists every job on it, not only the newest. Start the next one the moment a slot frees.
- A worker frees its slot once its PR is green, has no conflict and every point from an allowed reviewer is answered. It never stays alive waiting on review. Never hold a job back for a merge or a review.

## Test load
When the prompt has `Test processes: <n>`, every test runner a worker starts stays at that parallelism (for example `--maxWorkers=<n>` in jest and vitest, the concurrency of a mutation runner, the workers of a model checker, `--parallel=<n>` in nx). Never run mutation testing or a model check on files the change does not touch.

## Pushes under load
- The weakened-test check of `pr-worker-brief` runs before every push. Its failure is never bypassed with `--no-verify`.
- A pre-push hook that fails only on load timeouts, in tests the change does not touch: rerun the tests the diff touches on their own. If they pass, and my owner allowed it ("My owner allowed --no-verify when a hook fails only on load timeouts"), push with exactly `git push --no-verify`. Never `git -c core.hooksPath` or `HUSKY=0`. Lint, typecheck and the tests on the diff must still pass locally, and CI still runs. Without that permission, the push waits and my owner gets the exact failure.
- A worktree whose `node_modules` is a symlink to another worktree can fail builds for unrelated reasons. The worker does a real install there.
