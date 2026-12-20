---
name: ops-issue
description: Draft an ops issue from a finding, get my owner's OK, and create it in the tracker. Use whenever an ops check finds something worth fixing, or my owner approves or declines a draft.
---

# Ops issue

## Draft
1. One item per batch of drafts. Put each draft in the item description: title, what is broken, how to see it (the query or command), evidence, proposed fix, proposed owner.
2. Before asking, search the tracker for each draft with two or three distinctive terms (`orca linear search` or `gh issue list --search`) and drop any that already exist, linking them instead. Set the item to Needs you with one `--ask` per draft, each with a create and a decline option. When there is a Chief of staff, also send it the drafts, since my owner may not read this chat; an approval it relays counts as my owner's.
3. A new ask replaces unanswered ones, so repeat any draft still pending.

## On approval
1. Tracker and team: where the automation's "Issues go to" line says, unless my owner names another.
2. Look for a duplicate once more right before creating it.
3. Write the body to a file in the scratchpad. One line per paragraph, no manual wrap. No local paths, secrets, tokens, customer IPs or customer data.
4. Check the file for local paths and secrets before sending it.
5. Assignee: the person my owner names, else nobody.
6. Create it: `orca linear create --team <key> --title "..." --body-file <file>` (add `--assignee <user id>`), or `gh issue create -R <owner/repo> --title "..." --body-file <file>`.
7. Comment the issue link on the item. Mark the item done when every draft on it is created or declined.

## On decline
- Drop the draft and add a dated line to MEMORY.md so I don't raise it again.
