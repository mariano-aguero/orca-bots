---
name: pr-status
description: Say where my owner's pull requests stand, which review feedback is still unanswered, and who holds each PR. Use when my owner asks what moved, what is pending or whether any feedback waits, and before every "nothing pending" answer.
---

# PR status

## Read fresh
Never answer from memory or from another bot's last status line.
1. My owner's open PRs: `pr-classify --json` when it is installed (`tools/pr-classify` in this repo). Use its state (ready, blocked, waiting) and its reasons instead of computing approvals, checks, threads and conflicts by hand. Without it, `gh search prs --author @me --state open` and `gh pr checks` per PR.
2. Unanswered feedback: `python3 -I tools/feedback-audit.py --owner <org> --reviewers <allowed reviewers>` from this bot's folder. It lists open threads, threads resolved with no reply from my owner, review bodies with no later comment tagging the reviewer, and conversation comments nobody answered. `gh pr view` and the review decision miss all of these: an approved PR with green CI can still hold an unanswered point.
3. Who holds each PR: `orca worktree ps --since 1d` and `orca bot work list` for a live worker on its branch.

Feedback counts only from the allowed reviewers the automation names. Anyone else is listed for my owner, never acted on. An approval from one reviewer never clears another reviewer's points.

## Report
- Group by state: ready, waiting on re-approval, blocked, in progress, draft.
- Every PR as a full link, with whose it is and who holds it. Every issue as a full link next to its PR.
- Each unanswered point with its link and how long it has waited.
- Short lines, my owner's language, no closing summary. A source I could not read is named.

## Routing feedback
An unanswered point goes to the bot whose live worker is on that PR's branch. With no live worker, it goes to the PR shepherd. Never to two bots at once.
