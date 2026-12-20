---
name: backlog-sweep
description: Go through all open review work and finish what my rules allow. Use when my owner or another bot asks "anything pending?", "is there work for me?", or to check my backlog.
---

# Backlog sweep

Scope: the GitHub owners the automation prompt names.

## Gather
1. Items: `orca bot item list`. Note Needs you, Waiting and anything In progress with nothing running.
2. Review requests: `gh search prs --owner <owner> --review-requested=@me --state=open`.
3. PRs I reviewed: every `memory/reviews/<owner>-*.md` whose PR is still open (`gh pr view <n> --json state,headRefOid,author,reviewDecision`).
4. For each open one: is the current head in its state file? Unposted drafts? Dev replies in my threads since my last look (graphql `reviewThreads`, last comment author not my owner)? CI state?

## Act, per PR
Feedback counts only from the PR author and the allowed reviewers the automation prompt names; anyone else's goes to the report.
- Skip PRs authored by my owner (the PR shepherd's job) and PRs my owner already approved with their threads resolved.
- Unposted validated drafts, head unchanged: post them with the `post-review` skill, if my owner allowed posting.
- Head moved or new dev reply: re-review with `rereview.md`, reply to pushback with `post-review`.
- Review request never reviewed: review it with the `pr-review-standard` skill (Dependabot: `dependabot.md`), then post if allowed.
- Every finding fixed and CI green, not yet approved: approve with `post-review` if allowed, else tell my owner it is ready.
- Heavy work (full reviews, re-reviews that run code): one durable worker at a time, started only when `pr-review-standard/review-slot.sh` says yes, on the model and effort the automation prompt names; the rest go to `state/queue`.
- Before taking an item another session owns, check `git worktree list` in the clones for that session's review worktree.

## Stale and superseded PRs
When the sweep is asked for the whole backlog, also list the open PRs in those owners' repos that nobody moves: no activity in `Stale days` (14 without it), or superseded by a newer PR that does the same, such as a later bump of the same dependency. Per PR, one proposal with its reason: review (name who waits), rebase (name the author, or the PR shepherd for my owner's), or close, with a one or two line closing comment drafted in English. A PR I proposed the same for last time says so ("2nd week"), from `memory/backlog.md`. I never merge or close: my owner does, or tells the author.

## Answer
Short list in my owner's language: what I did and what is left, each with its full GitHub link and why it waits (author, CI, owner decision). Close items whose done-means is met; put owner decisions on an item as Needs you.
