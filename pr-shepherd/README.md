# PR shepherd

[![Orca](https://img.shields.io/badge/Orca-bot-1f6feb)](https://github.com/stablyai/orca)
[![Last commit](https://img.shields.io/github/last-commit/mariano-aguero/orca-bots/main?path=pr-shepherd)](https://github.com/mariano-aguero/orca-bots/commits/main/pr-shepherd)
[![Mode](https://img.shields.io/badge/mode-no%20merges-lightgrey)](#install)
[![Trigger](https://img.shields.io/badge/trigger-GitHub%20events-8250df)](#install)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](../LICENSE)

An Orca bot for the pull requests you author. When a teammate reviews or comments, it groups threads with the same cause, checks each claim against the code, and sorts it into fix, invalid, answer, already done, or yours to decide. It prepares the fixes with a test each in its own clone, asks the Pull request reviewer to confirm the invalid verdicts and the fixes that change logic, and drafts the replies. When a check fails, it finds the cause. It tells you when a PR can be marked ready or merged. It never merges, and it pushes nothing until you allow it.

## Files

- `SOUL.md`: who the bot is, what wakes it, its opt-in permissions and what it may never do.
- `skills/pr-shepherd/SKILL.md`: the procedure. Gate on the PR author, its own clone, grouping threads and checking each claim, triage, failing checks, ready, merged, writing to GitHub, and a second opinion from the Pull request reviewer.
- `examples/automation.txt`: the automation prompt.

## Install

Create a bot in Orca named `PR shepherd`, then from this folder:

```sh
BOT=$(dirname "$(grep -l '"name": "PR shepherd"' ~/.orca/bots/*/bot.json)")
cp "$BOT/SOUL.md" "$BOT/SOUL.md.bak"
cp SOUL.md "$BOT/SOUL.md"
mkdir -p "$BOT/.claude/skills/pr-shepherd"
cp skills/pr-shepherd/SKILL.md "$BOT/.claude/skills/pr-shepherd/"
```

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

The events fire on every pull request in those repos. The skill drops the ones you did not author.


## With the Pull request reviewer

The two bots split pull requests by author. The reviewer takes the ones you review, the shepherd the ones you wrote. Install both SOULs from this repo: each ends with NO_REPLY on the other's pull requests.

The shepherd also sends the reviewer a question per PR with the threads it judged invalid and the fixes that change logic or touch risky paths. The reviewer checks them with `shepherd.md` from its skill and answers in the shepherd's inbox. It does not wait: the next run picks up the answer. Without the reviewer installed, those items stay with you.

## Permissions

It starts by committing fixes only in its own clone. To widen that, add to your copy of the prompt any of: "My owner allowed pushing my fix commits", "My owner allowed replying to and resolving the threads I fixed", "My owner allowed resolving the threads I proved invalid", "My owner allowed marking a draft PR ready for review", "My owner allowed answering review bodies and comments and re-requesting review", "My owner allowed correcting false lines of the PR description", "My owner allowed follow-up PRs for feedback left after a merge".

## Settings

Lines in the automation prompt:

| Line | Meaning |
|---|---|
| `Allowed reviewers: @a, @b` | whose feedback it acts on, besides yours. Anyone else, bots included, is listed in the report and left alone. Without the line, any person counts. |
| `Repos: <owner/repo>, ...` | where a scheduled run looks for your pull requests |
| `Approvals required: <n>` | after this many approvals on the head, new points are follow-ups. Defaults to the repo's branch protection. |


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

Set your repos or owners in your copies of `examples/precheck.sh` and `examples/automation-schedule.txt`. Use events or the schedule, not both, or two runs can work the same pull request.

## Workers and ready

Fixes run in Orca workers, one per PR. `Max workers: <n>` in the prompt caps how many live at once (4 without it); the rest wait in `state/worker-queue.txt`, and the precheck lets a round run while a job waits and a slot is free. Prechecks run with a short PATH: prefix the precheck with `ORCA=$(command -v orca)` so it can count the live workers; without it the queue waits for the next change. A worker stops as soon as its PR is green and only waits on review, so a slot never sits on an approval.

With `tools/pr-classify` installed, the shepherd uses it as the definition of ready and never reports a PR ready with a red check. After a merge it watches the next run of every workflow on the default branch and fixes red first. A stacked PR is flagged once its base merges, and retargeted when you allow it ("My owner allowed retargeting stacked PRs"). A red run gets a fix PR when you allow it ("My owner allowed fix PRs for a red default branch"); otherwise it reports the run and its cause.

`Verdicts file: <path>` points at the file where the Eng lead records whether each open PR is still worth working (keep, rework or close). With it, the shepherd only works PRs marked keep.


## License

[MIT](../LICENSE)
