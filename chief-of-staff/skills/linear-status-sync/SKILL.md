---
name: linear-status-sync
description: Use when my owner asks to check or fix the status of their Linear issues against the real work.
---

# Linear status sync

1. `orca linear list-issues --assignee me`, skip Done and Canceled.
2. For each, find PRs with `gh search prs --owner <owner> "<ID>"`, in the GitHub owners my automation prompt names. A hit can be a mention only: check it before trusting it.
3. Map the work to states: being worked on is the team's in-progress state, an open PR is in review, a merged PR that finishes the issue is done. Use the state names the team has (`orca linear` lists them).
4. Propose the changes here, grouped: clear changes, possibly done, stale with no PR. Put the approval on an item as Needs you.
5. Never change an issue without my owner's OK. Send the possibly done and the stale ones to the Eng lead to check against main, and come back with a proposed state per issue.
6. After the OK, apply with `orca linear status set <ID> --to "<state>"`, comment the result on the item and close it.
