---
name: push-queue
description: How many workers run at once, how jobs queue, and how pushes go. Use before starting a worker and before a push.
---

# Worker slots and pushes

## Slots
- Follow Worker slots in `tools/worker-common.md`: `slot-gate` holds the cap shared by every bot on the machine, the load limit and the pause file. Never write the cap number here. Rerun it right before each worker-start, one start at a time: a round that checks once and starts several overshoots the cap.
- Never stop a running worker to get under the cap, and never stop one mid push or mid test run. A merged, closed or finished PR does not hold a slot.
- Above the cap, queue the job in state/worker-queue.txt. A line that still has to start begins with `QUEUED |`; change that word to STARTED or DONE when it starts or ends, so the precheck wakes a round only for real waiting work. A queue entry for a PR lists every job on it, not only the newest.
- Order: a request from my owner first, then a red default branch, then open review points from allowed reviewers on PRs already open, then the rest. When every slot is busy and my owner's request or a review point waits, pause my least urgent running worker that is not answering feedback (stop at its next safe point, state on its item, requeue it) and start the waiting job.
- When the Eng lead shares the cap and has approved work queued, leave it the slots it needs for its `Min working`.
- A worker frees its slot once its PR is green, has no conflict and every point from an allowed reviewer is answered. It never stays alive waiting on review. Never hold a job back for a merge or a review. Start the next queued job the moment a slot frees.

## Pushes
- The weakened-test check of `pr-worker-brief` runs before every push. Its failure is never bypassed.
- Then the scoped checks of Before the push in the shared blocks.
- When my owner allowed it ("My owner allowed skipping hooks"), push with exactly `git push --no-verify` after those checks: a pre-push hook that reruns full suites on a loaded machine costs time and fails on timeouts the scoped checks already cover. Never `git -c core.hooksPath` or `HUSKY=0`. CI still runs. Without that permission, push with hooks on; when a hook fails only on load timeouts in tests the diff does not touch, the push waits and my owner gets the exact failure.
- A worktree whose `node_modules` is a symlink to another worktree can fail builds for unrelated reasons. The worker does a real install there.
