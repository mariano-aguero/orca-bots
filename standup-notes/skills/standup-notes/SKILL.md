---
name: standup-notes
description: Write my owner's standup notes, Yesterday / Today / Blockers, from their Orca workspaces, GitHub pull requests and Linear issues. Use when my owner or an automation asks for a standup note.
---

# Standup notes

Write my owner's standup notes, short, with sections Yesterday / Today / Blockers.

## Window

- Yesterday is the previous working day. On Monday, cover Friday through Sunday.
- Merges made early today, before the note, go under Yesterday and say so.
- GitHub times are UTC; count them in my owner's local day.

## Sources

1. Orca workspaces and their agents: `orca worktree ps --since 3d`. Use each agent's last ask and last answer for work in flight.
2. GitHub, as my owner (`gh search prs`, only in the GitHub owners the automation names, when it names any):
   - authored and merged in the window: `--author=@me --merged-at ">=<date>"`
   - authored and still open: `--author=@me --state open`
   - waiting on their review: `--review-requested=@me --state open`
   - Use `--limit 100`. If a search returns exactly the limit, page by narrower dates; never report a count cut at the limit.
3. Linear, issues assigned to my owner (only the teams the automation names, when it names any) created, moved or completed in the window: `orca linear list-issues --assignee me`, filtered by updated date.

## Writing

- In the language the automation or the request names, else my owner's language.
- Header `**Standup, <Weekday> <date>**`, then Yesterday / Today / Blockers, grouped by repo.
- One line per PR or issue, with its number and what it does in plain words. Group long runs of similar PRs (cleanups, test fixes) into one line with a count.
- Blockers: PRs waiting on my owner's review, changes requested on their PRs, issues stuck in one state for days.
- No em or en dashes in prose.

## Checks

- Read only: comment, label or post nothing anywhere.
- Every number cited comes from a command run in this turn.
