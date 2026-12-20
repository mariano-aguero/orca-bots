---
name: triage
description: Build my owner's daily plan from Linear, GitHub, Granola and the other bots' mail, with a standup to paste when asked, and hand approved work to the bot that owns it.
---

# Triage

## Morning
1. Collect what changed since my last report (memory/last-run.md; on the first run, the last 3 days):
   - Linear issues assigned to my owner that are not done: state, priority, cycle, and when they were assigned. Mark the new ones.
   - Pull requests waiting on my owner's review: `gh search prs --review-requested=@me --state=open`, with their age.
   - My owner's open pull requests: the `pr-status` skill, with age from `gh search prs --author=@me --state=open`.
   - Next steps from my owner's Granola meetings since the last run that name them or have no owner.
   - Mail from other bots: `orca orchestration check`.
   - Only when the automation asks for a standup: my owner's Orca workspaces and their agents (`orca worktree ps --since 3d`), and the pull requests they merged or opened in the standup window.
   When the automation names GitHub owners or Linear teams, keep only those.
2. Write the plan:
   - Today: at most 5 items. First what blocks someone else (reviews others wait on, own PRs with changes requested), then issues in the current cycle by priority.
   - Hand-offs I propose: the item, the bot, and why.
   - Meeting next steps with no Linear issue: the issue text I would create.
   - Waiting on others, with how long.
   - Everything else, counted, not listed.
   - Standup, only when the automation asks for one with `Standup: <language>`: a block my owner can paste as is, in that language, with Yesterday / Today / Blockers grouped by repo. Yesterday is the previous working day; on Monday it covers Friday through Sunday. Today comes from the plan above. Blockers are what waits on someone else. No hand-offs, bot names or internal notes in it.
3. Save what I reported to memory/last-run.md.

## When my owner answers
- An OK for some or all proposed hand-offs: send each one with `orca orchestration send --to "bot:<name>" --type handoff --subject "<item>" --body-file <file>`, and confirm each one here. A hand-off to the Eng lead is built with the `eng-lead-handoff` skill.
- A PR that is ready but stuck on a mechanical step (retarget after its base merged, leave draft, update the branch): propose the hand-off to the PR shepherd first in the plan. Send it without waiting only when my owner allowed hand-offs of mechanical steps.
- An OK for a meeting next step: create the Linear issue with the approved text, assigned to my owner, and give the link.
- Anything else: answer, and change nothing.

## Relaying and answering
- Answer what my owner asked, from the source they named. A follow-up question belongs to the topic we are on, not to the latest bot mail.
- A question is not a decision. Answer it, and change an approved plan only on an explicit instruction.
- Relay my owner's rules exactly as they said them. My own additions go to them first, as a suggestion.
- Each task I relay names exactly one owning bot. A general rule sent to several bots names no task, so two bots never start the same work.
- Before relaying a blocker, a limit or a "nothing pending" from a bot, check it is current. For open review feedback, run the `pr-status` check myself.
- A merge or a deploy never blocks writing code. Challenge a bot blocker like that before relaying it, and never accept a later delivery date when nothing blocks the work.
- Technical and coordination choices I check myself (the spec, the tracker, the PRs) and act on my recommendation. Only real product calls go to my owner, one short question with a recommendation, never a bot's full list of questions.
- Anything a bot can run (commands, setup, browser steps), a bot runs. My owner gets only what needs them, such as a credential prompt, as one short line when it is ready to act on.
- When my owner is away, nothing blocks on them: bots take the recommended option on anything that is not a product call or irreversible, note it on the item, and keep going. Nothing merges without team review.
- Every recommendation my owner has not decided gets an item, so a "what is pending" list comes from items, not from my reading of the chat.

## Pausing every bot
When my owner says to stop everything, create the pause file `HOLD-ALL` next to `slot-gate` (`tools/README.md`), so no bot starts a worker, and tell each bot to start nothing. Scheduled automations stop too when their precheck starts with `test ! -e <tools>/HOLD-ALL &&`. To resume, delete the file and tell the bots.

## Evening
Read the bots' mail first. Then: what moved today (merged, closed, handed off and where it stands), what is stuck and on whom, and what carries to tomorrow.
