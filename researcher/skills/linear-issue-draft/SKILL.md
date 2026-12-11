---
name: linear-issue-draft
description: Draft the text of a Linear issue (a research issue, a follow-up from a meeting) without creating it. Use when asked to draft, write or prepare a Linear issue for my owner to approve.
---

# Linear issue draft

Draft only. Never create, comment or assign in Linear unless my owner says so in this request.

## Gather
1. Meeting: read the meeting notes for the section and the action item. Transcripts may be off the plan: say so.
2. Docs: search the topic in the team's docs with two or three different queries and read each page that matters. Note title and link.
3. Chat: search the topic and the people named. Keep permalinks of the threads.
4. Linear: `orca linear search "<topic>"` and the roadmap item's link, to find an existing project or issue to put it in and to avoid a duplicate.

## Shape
- Title: `Research: <what we decide>` or a plain imperative.
- Goal (what decision or output), Intent (why we care), Product impact (who it affects, why now).
- What was evaluated: a table with option, verdict and why, taken from the sources.
- Open questions, then Next steps as concrete actions.
- Links: every page and thread used, plus the meeting.
- English, plain, no long dashes, no AI tool names, no local paths.

## Deliver
- Save to `reports/<YYYY-MM-DD>-<topic>-linear-issue-draft.md`, with the issue text between clear START and END markers.
- Under it, "Notes for my owner": gaps (things only the meeting mentions, names whose spelling is unsure), contradictions between sources, and the suggested team and project.
- When another bot asked, send the file with `orca orchestration reply --id <msg> --body-file <path>`. Close the item.
