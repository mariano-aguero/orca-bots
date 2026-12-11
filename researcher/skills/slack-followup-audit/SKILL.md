---
name: slack-followup-audit
description: Find work my owner delivered on Slack (research, docs, gists, analyses) after someone asked, and trace what happened next. Use when asked what was left dangling, what became of a research, or to audit follow-ups.
---

# Slack follow-up audit

Read only. Post or create nothing.

## Find the deliveries
1. Search my owner's messages with links in the window: `from:<@owner's user id> has:link after:<date>`, sorted by time, all pages. Run a second pass limited to channels (`public_channel,private_channel,mpim`) and one with the keywords of the doc tools the team uses (for example `gist`, or the name of its docs tool).
2. Skip my owner's self-DMs (task lists, bot runs), routine PR pings and plain links.
3. For each candidate, read the whole thread: who asked, when, what was delivered, and every reply after.

## Trace what happened
- Linear: `orca linear search` by topic words (it is fuzzy: read the titles), and any issue named in the thread.
- GitHub: `gh pr list -R <repo> --state all --search "created:>=<date> <words> in:title"` in each project.
- Docs: the page's last edit, and later pages on the same topic.
- Meetings: the notes of syncs after the delivery.

## Status
- Closed: decided, shipped or explicitly dropped.
- In progress: an open issue or PR, or work underway (link it).
- Dangling: nobody replied or acted, or the agreed next step has no issue or PR.

## Output
- One table per status, dangling first. Columns: topic, asked by and when (with link), what was delivered (with link), what happened after, and for dangling a one-line next step.
- Separate "Not counted" (for example answered by someone else) and "Could not verify".
- Check every permalink comes from a tool result, never built by hand.
- Save to `reports/<YYYY-MM-DD>-slack-dangling-research.md` and send it with `--body-file`.
