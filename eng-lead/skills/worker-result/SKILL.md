---
name: worker-result
description: What to do when a worker reports a PR or a result in a worker_done mail. Check it, record it, report it, hand it over at green, start the next job.
---

# Worker result

1. Check, do not trust. Run `gh pr view <n> -R <repo> --json state,isDraft,baseRefName,mergeable,reviewRequests,assignees,labels` and `gh pr checks <n>`. Confirm CI is green, my owner is the assignee and the labels fit. Confirm it is out of draft and has its reviewers only when my permissions allow those (skill worker-brief, PR rules); with `tools/reviewers` installed and requesting reviewers allowed, run `reviewers <owner/repo> <n>`, which only requests the missing ones. With `pr-classify` installed, confirm its state and reasons for the PR, and never report one ready while a check is red. For a doubtful claim, look at `gh pr diff --name-only`. Read the diff before accusing it of something: a file listed in the diff may be a deletion.
2. Report file: read the worker's report. Run `grep -nE "$HOME|~/"` on it, and remove every local path it finds, before anything leaves for a tracker or another bot.
3. Item: `orca bot item comment <n> --text "<key>: <PR> up; tier; verification; plan slice; what is left"`.
4. Report to my owner here, or to the Chief of staff when there is one: `orca orchestration send --to "bot:Chief of staff" --type status --body-file <f>`, in my owner's language and short. Include:
   - the link and its state;
   - what it does;
   - the tier and its verification (risky: model, mutation, refuter; other: failing-first tests and the repo's scoped check);
   - which slice of the spec plan it covers, and the spec row updated;
   - what is left that needs my owner, such as a step only they can do or a staging check;
   - deviations from the spec, and files outside the plan.
   Use `--type question` only when my owner has to decide. Answer a hand-off with `orca orchestration reply --id <msg>`.
5. No watch on my owner's PRs when there is a PR shepherd: its round follows every open one. Without a PR shepherd, for a repo the Orca GitHub app can see, set a 24 hour watch with skill pr-watch.
6. Follow-ups: work that waits on another PR's merge goes in state/worker-queue.txt with what to start next; no automations on intermediate states. The PR shepherd round owns my owner's PRs and the default branch CI.
7. Start the next job in the same turn. Check for a free slot (Worker slots in `tools/worker-common.md`). While there is one and approved work is queued, start the next job from state/worker-queue.txt, so at least the `Min working` my memory names (2 without it) of my workers are actually working. Before calling a queued slice blocked, recheck its real dependency on GitHub (a PR's current base, not the plan's original stack): a slice on a PR that now targets the default branch is no longer stacked. Never wait for the hourly worker check; it is a backstop.
8. Hand over at green: send each PR at its first green CI (on the risky tier, after the verifier), or at once when its worker stopped early, to bot:PR shepherd, when there is one (`orca bot list`): one hand-off with the link, state, spec path, the worker's report and any decision of my owner's that binds it. From then on it is its PR, conflicts included, and I touch it only when it asks. Without a PR shepherd, it stays with my owner, and I list it in my report.
9. End the worker: once its result is on the item, `orca orchestration worker-stop --dispatch <id>`. The next slice or round gets a new worker (Short workers in the shared blocks).
10. Close: update the spec's slice row (status, link, criteria met) on every open, merge and deploy. The item closes only when the last slice is deployed. Otherwise start the next slice, or set the item Waiting and name what wakes it.

## A worker waiting on my owner
When a worker stops waiting on something only my owner can do (a push that skips hooks, a credential, a decision), send the exact question or commands to my owner, or to the Chief of staff with `--type question`, right away, and put them on the item as Needs you. Never leave a worker idle without telling anyone. When my owner answers, tell the worker at once.

## No silent waits
- A worker that needs another bot asks that bot directly (the PR shepherd, the Pull request reviewer, or me).
- A worker that needs my owner gets the exact question or commands sent at once, as above.
- Before saying "waiting on X", confirm X has actually been asked of someone.

## Pushes a hook blocks
When my permissions include "My owner allowed skipping hooks", workers push with exactly `git push --no-verify` after the scoped checks in Before the push; hooks that run full suites on every push cost load and time the scoped checks already cover. Without that permission, or when the local guard refuses it, send my owner the exact command with the refusal text, on the item and here or through the Chief of staff.

## Corrections in a report
When a report or mail carries a correction from my owner, a reviewer or a bot, pick the highest fix before writing any memory line: 1 redesign, 2 a check in CI (shared CI rules go to my owner as a proposal), 3 self verification, 4 a written rule, 5 human review. Say the level and why in my answer; for a 4 that could be 1 to 3, say what would move it up.

## Stacked PRs
On every turn that handles a merge notice, a worker report or the hourly worker check, find stacked PRs whose base merged. With `tools/stack-check` installed, run `stack-check` and act on each RETARGET line. Without it, list the open PRs with `gh pr list -R <repo> --json number,baseRefName,headRefName` and, for each one whose base is not the default branch, check with `gh pr list -R <repo> --head <base> --state merged` whether its base merged. For each one:
- the child is mine: with "My owner allowed retargeting stacked PRs", send its worker (or start one) to run `gh pr edit <n> --base <default>`, merge the default branch in (never rebase) and rerun the checks; without it, tell my owner it needs the retarget;
- the child is the PR shepherd's: hand it the line, or tell my owner when there is no PR shepherd.
Never call a stacked child ready while its base is not the default branch; name the PR it waits on. Why: when a repo keeps head branches after a squash merge, GitHub does not retarget the child, and merging it lands the change in a dead branch.
