# Eng lead

[![Orca](https://img.shields.io/badge/Orca-bot-1f6feb)](https://github.com/stablyai/orca)
[![Last commit](https://img.shields.io/github/last-commit/mariano-aguero/orca-bots/main?path=eng-lead)](https://github.com/mariano-aguero/orca-bots/commits/main/eng-lead)
[![Mode](https://img.shields.io/badge/mode-draft%20PRs%20only-lightgrey)](#install)
[![Trigger](https://img.shields.io/badge/trigger-hand-off-8250df)](#install)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](../LICENSE)

An Orca bot that takes an issue to a pull request without writing code itself. A worker restates the issue as a spec with checks a person can run and a plan of standalone PRs; the bot waits for your OK only when the spec holds a product decision, then new workers write the change, one per slice. On risky paths a fresh worker verifies it against the spec. The bot reports each PR with the evidence for each check and hands it to the PR shepherd at its first green CI.

## Files

- `SOUL.md`: who the bot is, what wakes it, its settings, its opt-in permissions and what it may never do.
- `skills/lead-issue/SKILL.md`: the procedure for new work. Item, worth check, phase 1 spec, your OK on product decisions, phase 2, verifier on the risky tier, workers.
- `skills/worker-brief/SKILL.md`: what this bot adds to every worker brief. Worth check, verification by risk, the PR plan, invariants, PR rules, screenshots, writing rules. The blocks it shares with the PR shepherd live in `tools/worker-common.md`.
- `skills/worker-result/SKILL.md`: what happens when a worker reports. Check the PR, report it, hand it to the PR shepherd at green, end the worker, start the next job, and retarget stacked PRs.
- `skills/pr-watch/SKILL.md`: PR watches you ask for by name, and workers stuck on a background task.
- `skills/owner-pr-conflicts/SKILL.md`: who merges the base into a PR by hand, before and after its first green CI.
- `examples/memory.txt`: the settings lines.
- `examples/automation-worker-check.txt`: the hourly worker check prompt.

## Install

Create a bot in Orca named `Eng lead`, then from this folder:

```sh
BOT=$(dirname "$(grep -l '"name": "Eng lead"' ~/.orca/bots/*/bot.json)")
cp "$BOT/SOUL.md" "$BOT/SOUL.md.bak"
cp SOUL.md "$BOT/SOUL.md"
mkdir -p "$BOT/skills" && cp -R skills/* "$BOT/skills/"
```

Orca links the skills when a chat starts. Hand it an issue in its chat, or let the Chief of staff hand it one after your OK. Tell it its settings once, as `examples/memory.txt` shows.

An hourly check keeps workers from waiting in silence. With `tools/automation-gate.sh` from this repo as its precheck, it skips the run when the machine is loaded:

```sh
orca automations create --bot "Eng lead" --name "Hourly worker check" \
  --trigger "30 * * * *" --runs-in chat --results-to chat \
  --precheck "$HOME/.local/bin/automation-gate eng-lead-workers <max_load> 40" \
  --prompt "$(cat examples/automation-worker-check.txt)"
```

## How it plans

Before planning, a worker checks the issue is still worth doing: whether the problem still exists, still fits the app and was not solved elsewhere. Keep goes on, rework and close come back to you with the evidence. The bot keeps the same verdict for your open PRs in `state/pr-verdicts.md`, which the PR shepherd reads with its `Verdicts file` setting.

The spec is a list of PRs that each stand alone, under 400 lines of production code, at most 2 deep in a stack, with an Invariants section in plain words that every model and property test encodes. A feature of several PRs ships through an integration branch with a draft parent PR. You approve product decisions: what a user sees or is charged, anything irreversible, scope. The bot decides technical choices with its recommendation and writes them on the item and in the PR. The spec stays in the bot's home and on its item, never in the repo or the tracker.

Verification scales with risk. Every PR gets tests that fail without the change and the repo's lint, typecheck and tests on the touched projects before each push. Risky paths (signing, permissions, payments, migrations, auth, concurrency, state machines, and what `.github/risky-paths` lists) also get a refuter, mutation testing on the changed files and a formal model of the invariants, plus a verifier worker that reruns every check and tests every claim in the PR against the diff. No worker may weaken an existing adversarial test, mutation config or model without your OK.

## Workers

`tools/slot-gate` decides whether a worker may start, from the cap shared by every bot on the machine, the load and a pause file; the rest wait in `state/worker-queue.txt`, your own requests first, then a red default branch. While approved work is queued, at least `Min working` workers (2 by default) are actually working, and the next job starts the moment one reports. Each worker does one job, a slice or a PR round, and ends; the next job gets a new worker with a short handover, because a long worker resends its whole context on every step. A worker owns its PR until the first CI is green, then the bot hands it to the PR shepherd, or back to you when the PR shepherd is not installed. Every worker caps its own test, mutation and model checker parallelism at 2.

## Settings

Tell it in its chat, so it keeps them in memory, or put them in the automation prompt:

| Setting | Meaning |
|---|---|
| `Worker agent`, `Worker model`, `Worker effort` | what every worker and subagent runs on. Without them, the bot's own. |
| `Min working: <n>` | workers kept actually working while approved work is queued, 2 by default |
| `Max workers: <n>`, `Max load: <n>` | live workers at once (4 by default) and the 1 minute load above which no new worker starts, only when `tools/slot-gate` is not installed |
| `Allowed reviewers: @a, @b` | whose review feedback workers act on, besides yours. Without the line, any person counts. |

## Permissions

It starts by having workers push to their own branches and open draft PRs, assigned to you and labeled. They merge nothing, and their replies to reviewers stay drafts in the report. To widen that, add to its memory or the automation prompt any of:

| Line | What it allows |
|---|---|
| "My owner allowed marking a draft PR ready for review" | a worker takes its green PR out of draft |
| "My owner allowed requesting reviewers" | a worker requests the reviewers that are missing |
| "My owner allowed replying to and resolving the threads I fixed" | a worker replies in each thread it fixed and resolves it once the fix is pushed |
| "My owner allowed answering review bodies and comments and re-requesting review" | a round of fixes ends with one comment tagging each reviewer point by point, then a re-request of their review |
| "My owner allowed retargeting stacked PRs" | once a base PR merges, the child is retargeted to the default branch and the default branch merged in |
| "My owner allowed pushing merges to handed-over PRs" | in `owner-pr-conflicts`, the worker pushes its merge commit to your PR branch |
| "My owner allowed skipping hooks" | workers push with `git push --no-verify` after the scoped checks, so a hook does not rerun full suites on a loaded machine |
| "My owner allowed tracker status changes" | the bot moves the issue to in progress, in review and done |

## Helper tools

The skills use these tools from this repo when they are installed, and say what to do by hand without each:

| Tool | Used for |
|---|---|
| `tools/worker-common.md` | the blocks every worker spec carries, shared with the PR shepherd |
| `tools/slot-gate` | whether a new worker may start, from the shared cap, the machine load and the pause file |
| `tools/connectors-off`, `tools/scratch-workspace` | starting a worker with less context, in a workspace of its own |
| `tools/context-size` | telling a worker when to hand over to a new one |
| `tools/test-capped`, `tools/mutation-lock` | scoped tests and one mutation run at a time before a push |
| `tools/overlap-check` | stacking PRs that touch the same files instead of racing them |
| `tools/rerequest` | a review re-request that checks it landed |
| `tools/stack-check` | stacked PRs whose base merged and that need a retarget |
| `tools/weakened-check` | blocking a push that weakens a model, a mutation config, a test or a threshold |
| `tools/reviewers` | requesting only the reviewers a PR is missing |
| `tools/pr-classify` | whether a PR is ready, blocked or waiting, and whether its How to test section holds real output |
| `tools/automation-gate.sh` | skipping the hourly check when the machine is loaded |

## Optional: pstack

If your workers run with pstack, `tools/worker-common.md` has a paragraph on when its reframe and sharpen passes are worth a worker's time. Without pstack, it does nothing.

## License

[MIT](../LICENSE)
