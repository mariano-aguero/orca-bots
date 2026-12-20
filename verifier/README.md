# Verifier

[![Orca](https://img.shields.io/badge/Orca-bot-1f6feb)](https://github.com/stablyai/orca)
[![Last commit](https://img.shields.io/github/last-commit/mariano-aguero/orca-bots/main?path=verifier)](https://github.com/mariano-aguero/orca-bots/commits/main/verifier)
[![Mode](https://img.shields.io/badge/mode-local%20runs-lightgrey)](#install)
[![Trigger](https://img.shields.io/badge/trigger-schedule-8250df)](#install)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](../LICENSE)

An Orca bot that runs your end to end verifier on the default branch and on pull requests about to merge, and tells you only when a user journey breaks or gets fixed. Each confirmed failure goes to one owner with an exact reproduction, so the fix lands with a regression test. It can also run mutation testing once per PR, so workers never wait on it.

This is a template around a verifier you already have: a script that drives your app the way a user does (a browser driver, a CLI, calls against a test environment) and checks each journey. The bot does not ship one.

## Files

- `SOUL.md`: who the bot is, what wakes it, its settings and what it may never do.
- `skills/verify-round/SKILL.md`: the procedure. Handling a round, routing a failure, adding a journey, mutation testing, requests in chat.
- `examples/automation.txt`: the automation prompt.

## What your verifier needs

- A command that runs a set of journeys against one commit and writes a result per journey.
- A digest command that compares the latest results with the last round and prints only what changed: a new failure, a fix, the verifier down, a notice such as test funds running low. It prints nothing when nothing changed.
- A test account for anything that needs one, with a budget per run, and every write undone at the end.

The digest is what keeps the bot cheap. The verifier runs in the precheck with no agent, and the bot wakes only when there is something to say.

## Install

Create a bot in Orca named `Verifier`, then from this folder:

```sh
BOT=$(dirname "$(grep -l '"name": "Verifier"' ~/.orca/bots/*/bot.json)")
cp "$BOT/SOUL.md" "$BOT/SOUL.md.bak"
cp SOUL.md "$BOT/SOUL.md"
mkdir -p "$BOT/skills" && cp -R skills/* "$BOT/skills/"
```

Write `memory/settings.md` in the bot's folder with the settings from `SOUL.md`. Then add the automation. The precheck runs the digest and starts a run only when it printed something:

```sh
orca automations create --bot "Verifier" --name "Verification rounds" \
  --trigger "0 10,14,18 * * 1-5" --runs-in new --results-to chat \
  --precheck "<verifier>/bin/digest" \
  --prompt "$(cat examples/automation.txt)"
```

Space the rounds by how long a run takes. Run the verifier from its own schedule (cron, launchd) an hour before each round, so the precheck only reads results.

## How it fits with the other bots

- The Eng lead and the PR shepherd own the fixes. The verifier sends a new failure to the live worker on that PR, else to the PR shepherd once the PR had its first green CI, else to the Eng lead.
- The Chief of staff gets one message per round with only what changed.
- Only the verifier drives the app. Other bots' verifier workers stick to tests and models, so the same flow is never driven twice.

## License

[MIT](../LICENSE)
