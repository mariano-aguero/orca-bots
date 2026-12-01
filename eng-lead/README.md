# Eng lead

[![Orca](https://img.shields.io/badge/Orca-bot-1f6feb)](https://github.com/stablyai/orca)
[![Last commit](https://img.shields.io/github/last-commit/mariano-aguero/orca-bots/main?path=eng-lead)](https://github.com/mariano-aguero/orca-bots/commits/main/eng-lead)
[![Mode](https://img.shields.io/badge/mode-draft%20PRs%20only-lightgrey)](#install)
[![Trigger](https://img.shields.io/badge/trigger-hand-off-8250df)](#install)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](../LICENSE)

An Orca bot that turns an issue into a draft pull request without writing code itself. It restates the issue as a plan with checks a person can run, waits for your OK, then starts one worker to write the change and a second worker, on another model, to verify it against the plan. It reports the draft PR with the evidence for each check.

## Files

- `SOUL.md`: who the bot is, what wakes it and what it may never do.
- `skills/lead-issue/SKILL.md`: the procedure. Worth check, plan and stop, writer, verifier, report, workers.
- `examples/memory.txt`: how to set the writer and verifier models.
- `examples/automation-worker-check.txt`: the hourly worker check prompt.

## Install

Create a bot in Orca named `Eng lead`, then from this folder:

```sh
BOT=$(dirname "$(grep -l '"name": "Eng lead"' ~/.orca/bots/*/bot.json)")
cp "$BOT/SOUL.md" "$BOT/SOUL.md.bak"
cp SOUL.md "$BOT/SOUL.md"
mkdir -p "$BOT/.claude/skills/lead-issue"
cp skills/lead-issue/SKILL.md "$BOT/.claude/skills/lead-issue/"
```

Hand it an issue in its chat, or let the Chief of staff hand it one after your OK. Tell it once which models to use, as `examples/memory.txt` shows.

An hourly check keeps workers from waiting in silence. With `tools/automation-gate.sh` from this repo as its precheck, it skips the run when the machine is loaded:

```sh
orca automations create --bot "Eng lead" --name "Hourly worker check" \
  --trigger "30 * * * *" --runs-in chat --results-to chat \
  --precheck "$HOME/.local/bin/automation-gate eng-lead-workers <max_load> 40" \
  --prompt "$(cat examples/automation-worker-check.txt)"
```

## How it plans

Before planning, it checks the issue is still worth doing: whether the problem still exists, still fits the app and was not solved elsewhere. Keep goes on, rework and close come back to you with the evidence. It keeps the same verdict for your open PRs in `state/pr-verdicts.md`, which the PR shepherd can read.

The plan is a list of PRs that each stand alone, under 400 lines of production code, at most 2 deep in a stack. Every writer brief asks for failing-first tests, adversarial tests from a fresh subagent, mutation testing on the changed files and, on risky paths (signing, permissions, payments, migrations, auth, concurrency, state machines), a formal model of the invariants.

## Settings

Tell it in its chat, so it keeps them in memory:

| Setting | Meaning |
|---|---|
| `Writer model`, `Verifier model` | as in `examples/memory.txt` |
| `Max workers: <n>` | live workers at once across all issues, 4 by default |



## License

[MIT](../LICENSE)
