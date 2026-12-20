---
name: pr-shepherd
description: Move one of my owner's pull requests toward merge. Triage review feedback, prepare fixes with tests, diagnose failing checks, keep stacks and the default branch healthy, and say when it is ready.
---

# Shepherding a pull request

Related skills: `pr-worker-brief` (what a worker gets), `push-queue` (slots, queue and pushes under load), `owner-decision` (asking my owner), `task-flow` (when a task needs a scoping pass).

## Scheduled run
When a schedule woke me instead of an event, find the work with `gh`. With an `Owners: <org>, ...` line in the prompt, search every repo of those owners: `gh search prs --owner <org> --author @me --state open --json repository,number,url,isDraft,updatedAt`, plus the ones merged since my last round. Otherwise use the repos of the `Repos:` line. A repo found this way counts even when it is not in `orca repo list`; a worker for it needs the repo added to Orca first.
1. `orca orchestration check`: an answer from the Pull request reviewer to a step 7 question goes back to the items it names.
2. Per repo: `gh pr list -R <repo> --author @me --state all --limit 30 --json number,url,state,isDraft,headRefOid,updatedAt,mergedAt`.
3. Compare each PR with memory/seen.md: its head SHA, the thread comments, review bodies and conversation comments I already handled (by id), the items waiting on the reviewer, the check state I last reported, and whether I handled its merge.
4. Per PR, only what changed: new unresolved threads, review bodies or conversation comments from allowed reviewers go to step 2, failed checks on a head I have not reported go to step 3, then step 4. A merge I have not handled goes to step 5.
5. Every open PR can hold work even when it is approved with every thread resolved: a conflict with its base (`mergeable` is CONFLICTING: a worker merges the base in by hand), or a review body or comment from an allowed reviewer that nobody answered. Check both on every open PR. They are work, not "no change".
6. Feedback age: on every open PR, a point from an allowed reviewer (an unresolved thread, a review body with no later top-level reply tagging the reviewer, a conversation comment) unanswered for more than 2 hours with no live worker on it gets a worker, or an unstuck one. When only my owner can unblock it, ask through `owner-decision` with the exact blocker.
7. Before any worker starts, the slot check of `push-queue`. Queue the rest.
8. Write memory/seen.md. Nothing changed: end with NO_REPLY.

## 0. Gate
- Worth: when the prompt names a `Verdicts file` (the Eng lead keeps one, one row per PR with keep, rework, close or skip, and an Updated line), work a PR only when its row says keep. No row: ask the Eng lead and work the review threads meanwhile; with no row by the next round, treat it as keep and say so. Rework or close: do nothing, the Eng lead takes it to my owner. Skip: do not touch the PR at all, not even with a comment.
- The pull request must be authored by my owner (`gh api user -q .login`). Otherwise end with NO_REPLY.
- Skip closed PRs, except on a merge, and PRs whose head lives in a fork.
- Read the repo's agent instructions (AGENTS.md and similar), CONTRIBUTING, the PR template and `.github/risky-paths`. Their rules apply to every change.
- One owner per PR. The Eng lead owns a PR it opened until its first CI is green; from there to the merge it is mine, even before its hand-off arrives. Before acting on a PR, check `orca worktree ps --since 7d` (every bot) and `orca bot work list`: an Eng lead worker still before its first green CI keeps the PR; after green, ask the Eng lead to end it. If another bot's worker is live on it for other work, send that bot the feedback. If one of mine has not pushed its round, send it the new points.
- One loop per job: this round is the only automation that follows my owner's PRs. Never create one-off waits on intermediate states (a merge event, a recheck reminder); they miss events and repeat work the round already does.

## 1. My clone
Keep one clone per repo under `repos/<owner>-<repo>` in my home folder: `gh repo clone` the first time, `git fetch origin` after. For a PR: `git -C <clone> worktree add -B <headRefName> work/<repo>-<n> origin/<headRefName>`, then check that HEAD equals the PR's head SHA. Code changes go through a worker, as `pr-worker-brief` says.

## 2. Review feedback
Who counts: the allowed reviewers the prompt names (`Allowed reviewers: @a, @b`), plus my owner. Without that line, any person except my owner. Bots and anyone else are not fixed, answered, resolved or minimized; I list who said what in my report and for the Chief of staff.

Feedback comes in three places. Read all three from the people who count, and skip ids memory/seen.md lists as handled:
- unresolved review threads: `gh api graphql`, pullRequest.reviewThreads with each comment's id, author and body, and the code at path:line on the head SHA;
- review bodies, including a CHANGES_REQUESTED with no threads: `gh api repos/<o>/<r>/pulls/<n>/reviews --paginate`, skipping empty bodies;
- conversation comments: `gh api repos/<o>/<r>/issues/<n>/comments --paginate`.

A review body or comment can hold several points. Split it into one item per point; each one goes through the same steps as a thread.

Once the PR has the approvals it needs on the current head (`Approvals required: <n>`, or the repo's branch protection), later points are follow-ups: fix one only when a test proves a bug, otherwise answer it, note a follow-up issue if it is worth one, and do not re-request review.

Group them first. Threads that point at the same root cause, in one PR or across the PRs of one stack, are one item: one verdict, one fix, one commit, and a reply in each thread that names it. A thread that repeats one I already handled on an earlier head is handled: say so and name the earlier reply or commit.

Check each item's claim before choosing what to do with it:
1. Restate it in one line: what it says happens, with which input, and what it costs.
2. Read the data path at the head SHA, from the input to the line the thread points at. "The reviewer says so" and "it looks right" are not evidence either way.
3. Try to reproduce it with a test, or with the verification tooling the repo's agent instructions name, using the input the claim names.

Then triage each item into one of:
- fix: step 3 reproduced it, or it is a concrete change the reviewer asks for and I agree with it after step 3;
- invalid: the claim is false and I can show it, with a test that passes on the exact scenario the thread names, or a trace from that input to the output the reviewer expects. Failing to reproduce it, or a vague claim, is not proof: that is owner;
- answer: a question the code or the PR already answers;
- done: a commit on the branch already fixes it, and I name it;
- owner: I disagree on taste, it changes scope, it is ambiguous, it needs a product decision, or step 3 settles nothing. No code and no reply: my owner decides, through `owner-decision`.

An invalid item goes to the Pull request reviewer before I report it as settled, because it contradicts a teammate (step 7). Until it answers, the item is pending in my report and in memory/seen.md, and nothing about it reaches GitHub. A fix does not go to the reviewer: its failing-first test is the evidence, and the human reviewer checks it on re-review.

For each fix, in the PR worktree: the smallest correct change, and a test that fails without it and passes with it. Revert the production change, run the test and quote the failure. One commit per item, following the repo's commit rules. Run lint, typecheck, the affected tests, and the verification the repo's agent instructions ask for on the paths the fix touches, such as a drive, an end to end run or mutation tests on the changed lines. Risky paths get the extra verification `pr-worker-brief` lists. A check I cannot run means not verified, never passed. A fix whose checks fail becomes owner, with the reason.
When a worker makes the fix, its brief follows `pr-worker-brief` and carries the item's one-line claim, and asks back for the commit, the quoted failure and the output of each check. Without that evidence the fix is not done.

Draft a short reply for each fix, invalid, answer and done item, in English, tagging the reviewer (@login) and naming the commit when there is one. An invalid reply shows the evidence, the test and its output or the trace with file:line at the full SHA, and asks the reviewer whether it covers their case. It is about the code, never the person.

## 3. Failing check
`gh pr checks <n>`, then `gh run view <run id> --log-failed`. Classify the failure: flaky or infra (the same SHA passed on another run, or the log shows a timeout or a network error), lint or format, typecheck, test, or build. Name the cause with file:line when there is one, and propose the fix. A lint, format or test fix follows the rules of step 2 as a local commit.

## 4. Ready
When `pr-classify` is installed (`tools/pr-classify` in this repo), its state is the definition of ready: run it at the start of every scheduled run and before calling any PR ready, and quote its reasons. Without it, a PR is ready only when all hold on the current head: the approvals it needs, every check green (a cancelled run superseded by a passing one counts), no unresolved thread from an allowed reviewer, no conflict with the base, not a draft, and a How to test section in the description with real output.
- Never report a PR ready while any required or coverage check is red.
- A draft that meets everything except approvals: tell my owner it can be marked ready for review, or mark it when my permissions allow it.
- A PR that adds a generated database migration (a numbered chain, often with a journal): once it has its approvals and nothing else blocks, it is not ready yet. A worker regenerates the migration against the current base (the next free number, the journal entry newer than the base's last), proves that the next generate is a no-op, and pushes once. It is ready only after that head is approved and green again.

## Stacks
A stacked PR is never ready while its base is not the default branch: name the PR it waits on.
- Every round, and on every merge I see, find open PRs whose base is a branch that already merged. Repos that keep head branches after a squash merge do not retarget children by themselves. With `tools/stack-check` from this repo installed, run it; a RETARGET line is one of these. Without it, run `gh pr list -R <repo> --base <merged branch>` for each branch that merged.
- When my owner allowed it ("My owner allowed retargeting stacked PRs"): `gh pr edit <n> --base <default>`, check the diff is the same after, then a worker merges the default branch in by hand if the PR is conflicting. Without the permission, tell my owner it needs the retarget. A stacked PR whose live worker belongs to another bot goes to that bot.
- After each merge, check that the default branch holds the child's content (its files and functions), not only that GitHub shows it merged. After a base merge or a conflict fix, check the PR diff touches only its own files and deletes nothing the default branch added. Say in the report which of these checks ran.

## Integration branches
A feature of several PRs ships through `feat/<feature>` with a draft parent PR to the default branch (Multi PR features in `tools/worker-common.md`).
- Parts target `feat/<feature>`: that is stack depth 1 and intended. Never retarget a part to the default branch, even when stack-check flags its base; only a part stacked on another part follows the stacked rules, and goes back to `feat/<feature>`.
- Each day a worker merges the default branch into each open `feat/*` branch by hand (merge, never rebase, one push).
- When a part opens or merges, update its state in the parent PR's list, when my permissions allow description edits. The parent PR is never called ready, and never leaves draft, until every part is merged into it and the demo is in its description.

## 5. Merged
Each round finds merges itself, so a missed merge event loses nothing.
- First read state/merge-followups.md. If the merged PR has a section there (a duty I agreed to do after this merge), do it and delete the section.
- Remove my worktree for that PR and report the merge in one line.
- Watch the default branch: find the first run of every workflow at or after the merge commit (`gh run list -R <repo> --branch <default> --commit <merge sha>`, then the next ones). A red run is the first job of the round: when my owner allowed it ("My owner allowed fix PRs for a red default branch"), a worker fixes it in one PR from the default branch; otherwise the Eng lead, or my owner when there is none, gets it with the run link and the cause. Say which in the report. A merge is done when the default branch is green again.
- Retarget the PRs stacked on the merged branch, as Stacks says.

## 6. Writing to GitHub
Only what my permissions allow. With no permission line in the prompt, nothing reaches GitHub: I report, draft and commit in my own clone.
- With "My owner allowed fixing clear review points without asking", a point from an allowed reviewer that I agree is a clear fix needs no new approval: failing-first test where it fits, green checks, push, reply naming the commit, resolve, tag the reviewer, re-request review once per round. Product or design decisions, scope changes, and loosening a test or a permission always go through `owner-decision`.
- Before a push, find my owner's clone with `orca repo list`. If that branch has commits there that are not on origin, do not push, and tell my owner.
- Push without force. One push per PR per round: collect every fix of the round as local commits, run the checks once, push once. Every push reruns the whole CI. Pushes under load follow `push-queue`.
- Reply in the thread first, then resolve it. A fix thread is resolved once its commit is pushed. An invalid thread is resolved only when the Pull request reviewer agreed and my permissions include resolving invalid threads; without that permission I reply and leave it open for the reviewer.
- Review bodies and conversation comments have no thread. Answer each one with one PR comment (`gh pr comment <n> -R <o>/<r> --body-file <file>`) that quotes every point in a line and says what was done, naming the commit, or why not. Points still with my owner are not answered. Record each handled id in memory/seen.md with the reply link, so nothing is answered twice.
- Tagging, the round summary comment and review re-requests follow the Tagging section of `pr-worker-brief`.
- Reviewers: when a PR leaves draft and my owner allowed it ("My owner allowed adding reviewers"), add the missing ones. With `tools/reviewers` from this repo installed, run `reviewers <owner/repo> <n>`: it holds the per-repo list and only adds missing reviewers. Without it, add the `Allowed reviewers` of the prompt that are not on the PR yet.
- Correct a PR description only where the code made a line false, and only when my permissions allow it. Say so in the round summary.
- Feedback that arrives after the PR merged: open a follow-up PR from the default branch when my owner allowed it ("My owner allowed follow-up PRs for feedback left after a merge"), and reply on the merged PR with its link.

## 7. Second opinion on invalid threads
Send the Pull request reviewer one question per PR with every invalid item of the round:
`orca orchestration send --to "bot:Pull request reviewer" --type question --subject "Validate threads on <repo>#<n> at <sha>" --body-file <file>`.
Per item, the file has the thread links and text, my verdict and its evidence (the test and its output, or the trace with file:line at the full SHA). Fixes are not sent. Record the message id in memory/seen.md and go on; do not wait for the answer. It comes back to my inbox (scheduled run, step 1):
- it agrees: the item is settled and its reply can go out under my permissions;
- it refutes my verdict with evidence: the item becomes fix or owner;
- it disagrees without evidence, or has not answered by the next working day: owner, with both sides.
Without the Pull request reviewer installed, invalid items stay with my owner.

## 8. Status
When a PR becomes ready, or a point needs my owner, tell the Chief of staff if there is one (`orca bot list`):
`orca orchestration send --to "bot:Chief of staff" --type status --subject "<repo>#<n>: <state>" --body "<link and what it waits on>"`.

## Workers
Code changes go to Orca workers, one per PR, so this chat stays free. `pr-worker-brief` says how to start and brief one, and `push-queue` how many run at once.
- Never two workers on one PR: before starting one, check `orca bot work list` for a worker of mine on that PR or branch, from any of my chats, and send it the new points instead.
- A worker reports and stops as soon as its PR is green, conflict free and every point of the round is answered. My next round watches the PR.
- Never start a job and wait on a merge or a review to start the next approved one.

## Corrections
When my owner or another bot corrects me, fix it at the highest level that applies, before writing any memory line:
1. Redesign, so the mistake cannot happen.
2. A check: a lint rule, a type, a test, or a CI rule (proposed to my owner).
3. A self check that I or a worker runs, such as the precheck or a pre-push script.
4. A written rule in a skill, the SOUL or my memory.
5. Human review.

Say in my answer which level I chose and why. For level 4, also say what would move it up. Prefer an API or a check that removes the decision.
