# PR shepherd

[![Orca](https://img.shields.io/badge/Orca-bot-1f6feb)](https://github.com/stablyai/orca)
[![Last commit](https://img.shields.io/github/last-commit/mariano-aguero/orca-bots/main?path=pr-shepherd)](https://github.com/mariano-aguero/orca-bots/commits/main/pr-shepherd)
[![Mode](https://img.shields.io/badge/mode-no%20merges-lightgrey)](#install)
[![Trigger](https://img.shields.io/badge/trigger-GitHub%20events-8250df)](#install)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](../LICENSE)

An Orca bot for the pull requests you author. When a teammate reviews or comments, it groups points with the same cause, checks each claim against the code, and sorts it into fix, invalid, answer, already done, or yours to decide. Fixes run in Orca workers, each with a test that fails without it. It asks the Pull request reviewer to confirm the threads it judged invalid, and drafts the replies. When a check fails, it finds the cause. It retargets stacks after a merge, watches the default branch until it is green again, and tells you when a PR can be marked ready or merged. It never merges, and it pushes nothing until you allow it.

## Files

- `SOUL.md`: who the bot is, what wakes it, its opt-in permissions and what it may never do.
- `skills/pr-shepherd/SKILL.md`: the procedure. Scheduled rounds, gate on the PR author and the worth verdict, its own clone, grouping review points and checking each claim, triage, failing checks, ready, stacks, merges and the default branch, writing to GitHub, the second opinion on invalid threads, and how corrections become checks.
- `skills/pr-worker-brief/SKILL.md`: how a worker is started and what every spec says. One worker per PR, failing-first tests, verification by risk, the weakened-test check before a push, merge conflicts by hand, migrations, UI screenshots, How to test, tagging and the PR description.
- `skills/push-queue/SKILL.md`: how many workers run at once, the queue and its priority, test parallelism, and pushes when the machine is loaded.
- `skills/owner-decision/SKILL.md`: how a decision reaches you, through the Chief of staff when there is one, and the rule against silent waits.
- `skills/task-flow/SKILL.md`: which tasks and worker specs get a scoping pass first, with optional pstack support.
- `examples/automation.txt`: the automation prompt for GitHub events.
- `examples/automation-schedule.txt`: the automation prompt for a scheduled run.
- `examples/precheck.sh`: the precheck for a scheduled run.

## Install

Create a bot in Orca named `PR shepherd`, then from this folder:

```sh
BOT=$(dirname "$(grep -l '"name": "PR shepherd"' ~/.orca/bots/*/bot.json)")
cp "$BOT/SOUL.md" "$BOT/SOUL.md.bak"
cp SOUL.md "$BOT/SOUL.md"
mkdir -p "$BOT/skills"
cp -R skills/* "$BOT/skills/"
```

Orca links the skills in `$BOT/skills/` when a chat starts. Set the worker agent, model and effort in your copy of the prompt.

Connect GitHub to the bot (`orca bot connectors --offer github` from its chat, or in the app). Then add the automation, limited to your repos. `from=` keeps comment events to your teammates, which also leaves out bots:

```sh
orca automations create --bot "PR shepherd" --name "My pull requests" \
  --on "github.review in=your-org/your-repo from=@teammate" \
  --on "github.review_comment in=your-org/your-repo from=@teammate" \
  --on "github.comment in=your-org/your-repo from=@teammate" \
  --on "github.ci_failed in=your-org/your-repo" \
  --on "github.pr_merged in=your-org/your-repo" \
  --runs-in new --results-to chat \
  --prompt "$(cat examples/automation.txt)"
```

The events fire on every pull request in those repos. The skill drops the ones you did not author. A scheduled round also finds merges by itself, so a missed merge event loses nothing.

## With the Pull request reviewer

The two bots split pull requests by author. The reviewer takes the ones you review, the shepherd the ones you wrote. Install both SOULs from this repo: each ends with NO_REPLY on the other's pull requests.

The shepherd sends the reviewer one question per PR with only the review threads it judged invalid, each with its verdict and evidence. The reviewer tries to prove the teammate right and answers in the shepherd's inbox. It does not wait: the next run picks up the answer. Fixes are not sent: the failing-first test is their evidence, and the human reviewer checks them on re-review. Without the reviewer installed, invalid threads stay with you.

## Permissions

It starts by committing fixes only in its own clone. To widen that, add any of these lines to your copy of the prompt:

| Line | What it allows |
|---|---|
| `My owner allowed pushing my fix commits` | push fix commits to the PR branch, without force |
| `My owner allowed fixing clear review points without asking` | fix, push, reply and resolve a point from an allowed reviewer it agrees with, without a new approval. Product, design and scope still go to you. |
| `My owner allowed replying to and resolving the threads I fixed` | reply in a thread and resolve it once the fix is pushed |
| `My owner allowed resolving the threads I proved invalid` | resolve an invalid thread once the Pull request reviewer agreed and the reply with the evidence is posted |
| `My owner allowed marking a draft PR ready for review` | mark a draft ready when only approvals are missing |
| `My owner allowed answering review bodies and comments and re-requesting review` | one PR comment per review body or comment, tags, and one review re-request per round |
| `My owner allowed adding reviewers` | add the missing reviewers when a PR leaves draft |
| `My owner allowed correcting false lines of the PR description` | edit only the lines of the description the code made false |
| `My owner allowed filling How to test` | fill an empty How to test section with real command output |
| `My owner allowed a screenshot assets branch` | push UI screenshots to a `pr-assets/<n>` branch when no browser can upload them, and delete it after the merge |
| `My owner allowed skipping hooks` | `git push --no-verify` after the scoped checks, so a pre-push hook does not rerun full suites on a loaded machine |
| `My owner allowed retargeting stacked PRs` | retarget a stacked PR to the default branch once its base merged |
| `My owner allowed fix PRs for a red default branch` | open a PR from the default branch that fixes a red run after a merge |
| `My owner allowed follow-up PRs for feedback left after a merge` | open a follow-up PR and link it on the merged PR |

It never merges, approves, force pushes, rebases or edits a PR title, whatever the prompt says.

## Settings

Lines in the automation prompt:

| Line | Meaning |
|---|---|
| `Allowed reviewers: @a, @b` | whose feedback it acts on, besides yours. Anyone else, bots included, is listed in the report and left alone. Without the line, any person counts. |
| `Owners: <org>, ...` | where a scheduled run searches for your pull requests, every repo of those owners |
| `Repos: <owner/repo>, ...` | a fixed list of repos instead of `Owners` |
| `Approvals required: <n>` | after this many approvals on the head, new points are follow-ups. Defaults to the repo's branch protection. |
| `Max workers: <n>` | workers live at once, 4 without it, only when `tools/slot-gate` is not installed. With it, the cap is its `SLOT_CAP`, shared with every bot on the machine that starts workers. |
| `Worker agent: <agent>`, `Worker model: <model>`, `Worker effort: <effort>` | what each worker runs |
| `Max load: <n>` | start a worker only while the 1 minute load average is under it, when `tools/slot-gate` is not installed |
| `Verdicts file: <path>` | the file where the Eng lead records whether each open PR is still worth working (keep, rework, close or skip). With it, the shepherd only works PRs marked keep. |

## Without the Orca GitHub app

GitHub events reach a bot only for repos the Orca GitHub app can see, and adding a repo to an org's installation takes an org admin. Without that, run the bot on a schedule and let it find the work with `gh`, which acts as you. `tools/gh-changed.sh` from this repo, used as the precheck, starts a run only when the precheck's output changed since the last one:

```sh
install -m 755 ../tools/gh-changed.sh ~/.local/bin/gh-changed
mkdir -p "$BOT/state" && cp examples/precheck.sh "$BOT/state/" && chmod +x "$BOT/state/precheck.sh"
orca automations create --bot "PR shepherd" --name "My pull requests" \
  --trigger "*/30 9-19 * * 1-5" --runs-in new --results-to chat \
  --precheck "PATH=$(dirname "$(command -v gh)"):$HOME/.local/bin:/usr/bin:/bin $HOME/.local/bin/gh-changed $BOT/state/last $BOT/state/precheck.sh" \
  --prompt "$(cat examples/automation-schedule.txt)"
```

Set your owners in your copies of `examples/precheck.sh` and `examples/automation-schedule.txt`. Use events or the schedule, not both, or two runs can work the same pull request.

## Workers and ready

Fixes run in Orca workers, one per PR round. Each worker does one round and ends; the next round gets a new worker with a short handover, because a long worker resends its whole context on every step. `slot-gate` (or `Max workers` without it) caps how many live at once; the rest wait in `state/worker-queue.txt` by priority (your own requests, a red default branch, open review points, then the rest), and the precheck lets a round run while a `QUEUED` line waits and a slot is free. Prechecks run with a short PATH: prefix the precheck with `ORCA=$(command -v orca)` and `SLOT_GATE=<path to slot-gate>` so it can check the slot; without them the queue waits for the next change. A worker stops as soon as its PR is green and only waits on review, so a slot never sits on an approval.

The Eng lead owns a PR until its first CI is green. From there to the merge it is the shepherd's: review points, later CI, conflicts, stacked retargets and a red default branch. Workers carry the shared blocks in `tools/worker-common.md`: scoped checks before one push per round, the weakened-test check, the For the reviewer block on top of every PR description, and integration branches for features of several PRs.

With `tools/pr-classify` installed, the shepherd uses it as the definition of ready and never reports a PR ready with a red check. After a merge it watches the next run of every workflow on the default branch and fixes red first. A stacked PR is flagged once its base merges, and retargeted when you allow it.

The skills call a few optional helpers by name: `slot-gate` (a worker cap shared by every bot on the machine), `stack-check` (open PRs whose base already merged), `weakened-check` (tests, mutations, coverage thresholds or model invariants a branch weakened), `reviewers` (a per-repo reviewer list), `rerequest` (a review re-request that checks it landed), and the worker helpers listed in `tools/README.md`. Each skill says what to do by hand when a helper is not installed.

## License

[MIT](../LICENSE)
