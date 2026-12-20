# orca-bots

[![Orca](https://img.shields.io/badge/built%20for-Orca-1f6feb)](https://github.com/stablyai/orca)
[![Bots](https://img.shields.io/badge/bots-9-8250df)](#bots)
[![Last commit](https://img.shields.io/github/last-commit/mariano-aguero/orca-bots)](https://github.com/mariano-aguero/orca-bots/commits/main)
[![License: MIT](https://img.shields.io/github/license/mariano-aguero/orca-bots?color=green)](LICENSE)
[![Stars](https://img.shields.io/github/stars/mariano-aguero/orca-bots?style=flat)](https://github.com/mariano-aguero/orca-bots/stargazers)

Bots for [Orca](https://github.com/stablyai/orca), ready to install. Each one does a single job for an engineering team, works as you through `gh` and your trackers, and keeps a person in charge of anything that reaches the main branch.

## Bots

| Bot | Starts on | What it does | Writes |
|---|---|---|---|
| [Pull request reviewer](pr-reviewer/) | A schedule that finds review requests and new commits, and mentions | Checks the PR against its task, verifies it by running the code with checks scaled to its risk, and drafts validated inline comments with suggested fixes, one review at a time | Nothing until you allow it |
| [Gardener](gardener/) | A request in chat, or a schedule | Removes useless comments, proven dead code, legacy APIs and obsolete tests in small PRs, and audits each layer of a repo's safety net | PRs against an integration branch, never merged; the audit is a report |
| [PR shepherd](pr-shepherd/) | A schedule, or a review, comment, failing check or merge on your own PR | Takes your PRs from their first green CI to mergeable: sorts review points, fixes them in workers with failing-first tests, diagnoses failing checks, keeps stacks and the default branch green, says when a PR is ready | Local commits until you allow pushes |
| [Chief of staff](chief-of-staff/) | A weekday schedule, or a request in chat | One plan from your issues, reviews, PRs, meetings and the other bots, hands approved work to the right bot, and checks every status line before it reaches you | Hand-offs and issues you approve |
| [Eng lead](eng-lead/) | A hand-off | Has a worker check the issue is still worth doing and write a spec of standalone PRs, asks you only about product decisions, then keeps short workers busy writing them up to their first green CI, with a fresh verifier on risky paths | Draft PRs |
| [Ops watch](ops-watch/) | A schedule and failed checks | Reports new production and staging problems with their likely cause, and drafts the issue | Issues you approve |
| [Researcher](researcher/) | A question in chat or Linear, a weekly and a daily schedule | Answers from primary sources, analyzes data, measures what a release or spec change means for your projects, diffs the pages you name, and drafts team write-ups and issues | Reports in its own folder, drafts you approve |
| [Verifier](verifier/) | A schedule whose precheck runs your end to end verifier | Drives your app on the default branch and on PRs about to merge, reports only journeys that broke or got fixed, and sends each failure to one owner with a reproduction | Journeys in its own folder; journey PRs you allow |
| [Competitor watch](competitor-watch/) | A weekly schedule, or a request in chat | What your competitors shipped, why they are doing well, and at most three suggestions, with a dated history per competitor | Nothing |

## Layout

Every bot folder has the same shape:

```text
<bot>/
  SOUL.md          who the bot is, what wakes it, what it reports, what it may never do
  skills/<name>/   the procedure, as a skill the bot runs
  README.md        what it does and how to install it
  examples/        automation prompts to copy, when the bot needs settings
```

The soul stays short and stable. The procedure lives in the skill, so it can improve without touching the bot's identity or its limits.

## Tools

- `tools/pr-classify/`: a read-only classifier that says whether each of your open pull requests is ready, blocked or waiting, with the reasons. The PR shepherd, the Chief of staff and the Eng lead use it as their one definition of ready. Its README has the config.
- `tools/gh-changed.sh`: a precheck for scheduled automations. It runs a read-only command and lets the run start only when the output changed, so a bot that polls GitHub with `gh` costs nothing when there is nothing new.
- `tools/slot-gate`: whether a bot may start a worker, from a cap shared by every bot on the machine, the load, and a pause file. Create `HOLD-ALL` next to it and no bot starts a worker until you delete it.
- `tools/worker-common.md`: the blocks every worker spec carries, kept in one place so the Eng lead and the PR shepherd never drift apart: short workers, scoped checks and one push per round, who counts as a reviewer, integration branches for features of several PRs, the For the reviewer block, and when to ask you.
- `tools/stack-check`, `tools/reviewers`, `tools/rerequest`, `tools/weakened-check`, `tools/overlap-check`, `tools/connectors-off`, `tools/scratch-workspace`, `tools/context-size`, `tools/test-capped` and `tools/mutation-lock`: the helpers those blocks call. `tools/README.md` has what each does, its settings and install.
- `tools/playbook-check`: a read-only check of every bot's `SOUL.md` and skills: broken frontmatter, skills a bot names but cannot load, rules copied across bots, and sizes.
- `tools/automation-gate.sh`: a precheck that skips a scheduled run when the machine's load is over a threshold, or when the same automation already started within a gap. Chain it before `gh-changed.sh`:

  ```sh
  install -m 755 tools/automation-gate.sh "$HOME/.local/bin/automation-gate"
  --precheck "PATH=$(dirname "$(command -v gh)"):/usr/bin:/bin sh -c '$HOME/.local/bin/automation-gate pr-shepherd <max_load> 20 && $HOME/.local/bin/gh-changed $BOT/state/last $BOT/state/precheck.sh'"
  ```

  The arguments are a name per automation, the highest 1 minute load average that may start a run, and the gap in minutes (20 when left out). Pick `<max_load>` above your machine's normal busy load (`sysctl -n vm.loadavg` on macOS, `/proc/loadavg` on Linux); left out, it is 4 per CPU, which a machine running many workers passes often. Prechecks run with a short PATH, so the `sh -c` wrapper gives both commands the same one. Stamps live in `$XDG_STATE_HOME/orca-bots`, or `$HOME/.local/state/orca-bots`.

### Scheduling several bots

Bots that start at the same minute compete for the same CPU and the same GitHub rate limit, and a run that starts while the last one still works duplicates it. Give each schedule its own minutes and gate every one of them:

| Automation | Schedule | Gap |
|---|---|---|
| Chief of staff, flow watch | `0 * * * *` | 40 |
| Pull request reviewer | `5,20,35,50 * * * *` | 10 |
| PR shepherd | `15,45 * * * *` | 20 |
| Eng lead, worker check | `30 * * * *` | 40 |

New automations get a free minute and the gate too.

### Keeping the cost down

Every step of an agent resends its whole context, so most of the cost of a busy setup is long sessions, not work. What helps most:

- One loop per job. Before adding an automation or a check, look for a bot that already does it. Only the PR shepherd's round follows your PRs; no bot sets one-off waits on intermediate states such as a merge event.
- Short workers. One worker per PR round or slice, ended when it reports, with a short handover for the next one. `tools/context-size` tells a worker when to hand over.
- Lean workers. `tools/connectors-off` starts a worker without the connectors and tools it never uses.
- Run on request what you do not need daily. A bot without a schedule costs nothing until you ask.
- A pause for everything. Create `HOLD-ALL` next to `slot-gate` and start each precheck with `test ! -e <tools>/HOLD-ALL &&`: no worker starts and no scheduled run fires until you delete it.

## Install

Every bot does its GitHub work with `gh`, so it needs `gh` installed and signed in as you. The Orca GitHub app is optional: with it, GitHub events wake the bots; without it, they run on a schedule and find the work with `gh`. Use one or the other for a bot, not both.

1. Create the bot in Orca.
2. Copy its `SOUL.md` and its skills into `~/.orca/bots/<bot>/`, as its README shows. Install the shared tools once, as `tools/README.md` shows; the bots that start workers need them.
3. Add the event or schedule that wakes it.
4. Optional: pin the bot's model and effort in `$BOT/.claude/settings.json`, so every run and every worker it starts uses them:

   ```json
   { "model": "<model>", "effortLevel": "medium" }
   ```

Every bot starts in a mode where nothing reaches your repos without you, and its README says how to widen that.

## License

[MIT](LICENSE)
