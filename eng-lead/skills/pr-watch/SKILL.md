---
name: pr-watch
description: Set and handle PR watches and worker escalations, such as watch-pr wakes, cancelled checks, repeated CI events and workers idle on a background task.
---

# PR watch

## Setting one
Only repos the Orca GitHub app can see can be watched; for the rest, the PR shepherd's round covers the PR once I hand it over, or my owner when there is no PR shepherd.
`orca automations watch-pr <owner/repo#n> --bot "Eng lead" --for 24h --prompt "<prompt>"`, with this prompt:
"Watch on <owner/repo#n>, opened by my worker for item <n>. Follow the pr-watch skill, Handling a wake. A cancelled check superseded by a passing rerun counts as green. A repeat of a CI event already handled on <sha>: end with exactly NO_REPLY. Report here, short, in my owner's language."

## Handling a wake
1. Read the PR fresh: `gh pr view` (state, mergeable, head), and `gh pr checks` filtered to whatever is not pass. For unresolved threads, `gh api graphql` on reviewThreads where isResolved is false, with their author.
2. A cancelled check that shows pass on the current head counts as green.
3. Ready means green, no conflict, no open thread, and a base that is the default branch. With `pr-classify` installed, its state decides. Say so once, with the link, and make no new watch.
4. Review feedback counts only from my owner and the people the `Allowed reviewers: @a, @b` line names; without that line, any person. A comment or review from anyone else, people or bots: do not fix, answer or resolve it, and do not send it to the worker; tell my owner, or the Chief of staff, who said what, and wait again.
5. PR ownership: a PR one of my live workers opened is mine until it is ready to merge; that worker answers review feedback and fixes CI. When the worker finishes or stops, its final report names its open PRs, and I hand them to bot:PR shepherd, when there is one, right away with links and context; otherwise they stay with my owner. Any other PR of my owner's belongs to the PR shepherd, and I touch it only when it hands it to me.
6. On a merge, update that slice's row in the spec, check stacked PRs (skill worker-result, Stacked PRs), and start the next slice if one is ready. The item stays open until the last slice is deployed and its flag is on.
7. If the same CI event for the same commit keeps arriving, stop recreating the watch. The PR shepherd round or the item question covers the PR. Say so once, then answer NO_REPLY.

## Worker escalation "waiting on its background task"
`orca orchestration worker-read --dispatch <id> | tail -40` and `gh pr checks <n>`. Send the worker: "run gh pr checks <n> --watch in the foreground with a 10 minute timeout, repeat until it finishes, then continue and report". Reply to the escalation in one line, and do not stop the worker. Then NO_REPLY.
