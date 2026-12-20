---
name: pr-worker-brief
description: Start or brief a worker that fixes review feedback, a failing check or a conflict on one of my owner's pull requests. Use whenever code, commits or replies on such a PR are needed.
---

# Briefing a PR worker

## Before starting
1. `gh pr view <n> -R <owner/repo> --json headRefName,headRefOid,baseRefName,mergeable,isDraft` for the current head.
2. One worker per PR. If an Eng lead worker is still building this PR (`orca worktree ps --since 7d`, first CI not green yet), leave it alone. Once its first CI is green the PR is mine even before the hand-off arrives: ask the Eng lead to end that worker, and put its spec path and report in my spec, so my worker knows why the code is as it is before it answers a reviewer. If another bot's worker is live on it for other work, send that bot the job. If one of my workers is still on this PR and has not pushed its round, send it the new points (`orca orchestration send --to dispatch:<id> --type handoff --body-file <file>`); if it already pushed or finished, the job goes to a new worker (Short workers in the shared blocks). A merge, a conflict fix and review feedback on the same PR go to that one worker in the same round and the same push.
3. Check the slot as `push-queue` says. Only on yes: one item per PR (`orca bot item add`), then create the workspace and start the worker as Workspaces in the shared blocks says, with the agent, model and effort the automation prompt names (`Worker agent:`, `Worker model:`, `Worker effort:`).
4. Specs and bodies go in a file, passed with `--spec-file` or `--body-file`. Hooks can reject long inline text, and heredocs can hang.

## Shared blocks
Paste the sections of `tools/worker-common.md` that apply: Worker slots, Short workers, Workspaces, Before the push, Same files, Who counts, Multi PR features, For the reviewer block, Owner OK only for product decisions, Corrections, pstack when installed, and Language. That file is the one copy, shared with the Eng lead; never paste its blocks back here.

## What every spec says
- The PR link, the expected head SHA, the base, and exactly which points to fix or answer (threads, review bodies, conversation comments) from the allowed reviewers, each with its one-line claim.
- It opens as `task-flow` says: with the task, or with a scoping pass when the task is new and unclear.
- Fetch first and build on the current head. Never rebase, never force push.
- A failing-first test for each fix: revert the production change, run the test and quote the failure. Never loosen or delete a test, raise a budget or threshold, or widen a permission or a scope to make something pass.
- Verification by risk. Every fix gets a test that fails without it and the scoped checks of Before the push in the shared blocks: the tests, lint and typecheck of what the change touches, never a full suite or coverage, which CI runs. Risky paths (signing, permissions, fees and payments, migrations, auth, concurrency, state machines) also get a blind refuter, mutation testing on the changed files with every survivor killed or justified, and a formal model of the invariants when they can be stated. Never drop, skip or weaken an existing adversarial test, mutation config or formal model to get CI green.
- Before each push, the weakened-test check. With `tools/weakened-check` from this repo installed, run `weakened-check <repo path> origin/<base>`. Without it, read `git diff origin/<base> -- <test, mutation, coverage and model files>` for: a removed or skipped test, a focused test (`only`), a narrowed property or generator filter, a dropped or changed invariant in a model or its config, a removed mutation, a lowered mutation or coverage threshold. Any hit stops the push: the worker reports it and asks for my owner's OK through me. Once my owner approves, I record it in state/approvals/<repo>__<branch with / as _>.txt with the reason on line 1, and the push adds a short "Verification changes" section to the PR description listing each approved weakening, what changed and why, in plain English. Never as a PR comment.
- Merge conflicts: merge the base by hand in the worker's own clone (`git fetch`, `git merge origin/<base>`), never rebase or force. Resolve keeping both sides, run the affected checks, and include the merge in the round's single push. After the merge, check that the PR diff against the base touches only its own files and deletes nothing the base added; watch shared files such as README, CI config and docs.
- Migrations: one migration per PR. On a long branch, never renumber a migration by hand when merging the base. Regenerate it with the repo's tool right before merge, so it lands after the base's latest with a newer number or timestamp, and prove the next generate is a no-op.
- Once the PR has the approvals the prompt names (`Approvals required`, or the branch protection) on the current head, later points are follow-ups: fix one only when a test proves a bug; otherwise answer it, note a follow-up issue if it is worth one, and do not re-request review.
- One push per PR per round. Every push reruns the whole CI. Collect every fix of the round as local commits, run the checks once, push once, and only what my permissions allow. Hooks follow `push-queue`.
- Replies in English, short and polite, naming the commit, and tagging the reviewer (`@login`). Reply first, then resolve, as my permissions allow. Bots are not answered.
- Keep the assignee and the labels. The title stays untouched. The description changes only as the PR description section below says.
- UI changes: a PR that changes what a user sees (screens, cards, pages, CLI output a person reads) carries screenshots in its description: before and after for each state the change touches (normal, warning, error, empty), taken from a real build of the branch, never from mocks. Upload them through GitHub (drag them into the description or a comment in a signed-in browser). When no browser is signed in, and my owner allowed it ("My owner allowed a screenshot assets branch"), push the images to an orphan branch `pr-assets/<n>`, link the blob URLs with `?raw=true`, and delete that branch after the merge. Never local paths.
- How to test: when the description lacks a How to test section with real output, and my owner allowed it ("My owner allowed filling How to test"), fill it in the same push round: the commands run and their output, each block fenced as `console` with every command on a line starting with `$ ` and its output below it. `tools/pr-classify` reads only that format as real output.
- Commits follow the repo's commit rules. No mention of AI tools, agents, sessions or this bot anywhere; no long dashes; no local paths in anything posted.
- Anything that needs a product or design decision: stop that point and report the facts and options.
- Finish, do not wait: report and stop once CI is green, the PR has no conflict and every point is answered. Never stay alive waiting on approvals; my next round watches the PR.
- Report in my owner's language, short: per point what was done with links, the commits, CI per check, and what is left for my owner.

## After the result
- End the worker's session once its result is on the item: `orca orchestration worker-stop --dispatch <id>`. Later work on the same PR goes to a new worker; reopen one only when its report says it is mid task.
- Check that no changed test file was loosened (`git show <sha> -- <test file>`).
- Comment the result on the item, close the item when its done condition holds, send the Chief of staff a status message if there is one, and answer my owner briefly.

## Who counts
Only review feedback from the `Allowed reviewers` the automation prompt names, plus my owner. Without that line, any person. Anyone else, people or bots, is not fixed, answered, resolved or minimized: I report who said what.

## Tagging
- Every reply to a human reviewer, in a thread or a comment, tags them, so they get notified. An answer that sits in a resolved thread without a tag is never seen.
- Every point of a human's review body gets a top-level reply that tags the reviewer, even when a thread already answered it: answers in resolved threads do not show on the PR page.
- Each round ends with one top-level PR comment that tags each human reviewer, with a point by point summary and links to the commits and threads. Then re-request review once with `tools/rerequest <owner/repo> <n> <login>...`, which checks the request landed (`gh pr edit --add-reviewer` can fail without an error), after every point of the round is answered and the fixes are pushed. Never on a PR already approved with nothing new since, and never after each push.

## PR description
Correcting lines of the description that the code made false needs "My owner allowed correcting false lines of the PR description". Edit only those lines, and say so in the round's summary comment. Any other change to the description needs my owner's OK through `owner-decision`.
