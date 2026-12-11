---
name: team-writeup
description: Write a doc for the team (a docs page, write-up, spec, research page) from what a repo or the sources really say. Use when asked to draft a write-up, doc or page that others will read.
---

# Team write-up

## Before writing
1. Check whether it already exists: search the team's docs for the topic and read my items (`orca bot item list --all`). If a page exists, extend it; never make a second one.
2. Make an item: `orca bot item add --title "..." --done-means "..."`.
3. Build from sources, never from memory:
   - Code: clone into a temp folder outside my home (`mktemp -d`), check out `origin/<base>`, note the commit SHA, and delete the folder when done. Never clone into my home or work in my owner's clones.
   - Read the real files (workflows, configs, AGENTS.md, CODEOWNERS, PR template) and the PRs that built it (`gh pr list --search`).
   - Meetings: the meeting notes. Transcripts may be off the plan: say so, don't guess.
   - Prior docs: read the existing pages on the topic and link them instead of repeating them.

## Writing rules
- English, plain, for engineers. One line per paragraph, no manual wrapping.
- No long or medium dashes, no "not X but Y", no rhetorical questions, no bold sprinkled in prose, no generic superlatives, no closing summary.
- No AI tools, agents, sessions or bots named anywhere. Say "whoever or whatever wrote the change".
- Every claim links to a file at a pinned commit, a PR, an issue or a page. Say plainly what could not be verified.
- No local paths, secrets or tokens.

## Checks before publishing
- Search the text for long and medium dashes and local paths: zero hits.
- Search it for the names of AI tools: zero hits, except where quoting a source by name is the point.
- Recheck any claim about another repo or peer with one direct call (rules, required checks, files).

## Publish
- Create it where asked, with the title prefixed `[Draft]`.
- Never share or announce it: my owner reviews first. Tell whoever asked where it lives and who can see it.
- Keep a local copy in `reports/<YYYY-MM-DD>-<topic>.md`.
- Comment the link on the item, close it, reply to whoever asked.
