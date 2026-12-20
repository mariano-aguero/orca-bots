# Competitor watch

[![Orca](https://img.shields.io/badge/Orca-bot-1f6feb)](https://github.com/stablyai/orca)
[![Last commit](https://img.shields.io/github/last-commit/mariano-aguero/orca-bots/main?path=competitor-watch)](https://github.com/mariano-aguero/orca-bots/commits/main/competitor-watch)
[![Mode](https://img.shields.io/badge/mode-read%20only-lightgrey)](#install)
[![Trigger](https://img.shields.io/badge/trigger-weekly%20or%20chat-8250df)](#install)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](../LICENSE)

An Orca bot that watches your competitors each week and tells you what they shipped, why they are doing well, and at most three things worth considering for your product. It keeps a dated history per competitor, so it sees trends and never repeats itself, and it checks your own code before saying you lack something. It only reads and reports.

## Files

- `SOUL.md`: who the bot is, what it keeps in memory and what it may never do.
- `skills/competitor-report/SKILL.md`: the procedure. First list, baseline, weekly run, report.
- `examples/settings.md`: what your product is, where its code lives, and the categories to watch.
- `examples/automation.txt`: the weekly automation prompt.

## Install

Create a bot in Orca named `Competitor watch`, then from this folder:

```sh
BOT=$(dirname "$(grep -l '"name": "Competitor watch"' ~/.orca/bots/*/bot.json)")
cp "$BOT/SOUL.md" "$BOT/SOUL.md.bak"
cp SOUL.md "$BOT/SOUL.md"
mkdir -p "$BOT/skills" "$BOT/memory" && cp -R skills/* "$BOT/skills/"
cp examples/settings.md "$BOT/memory/settings.md"
```

Fill in `memory/settings.md`. The first run proposes a list of competitors for you to edit. Then add the weekly run:

```sh
orca automations create --bot "Competitor watch" --name "Competitors weekly" \
  --trigger "0 9 * * 1" --runs-in new --results-to chat \
  --prompt "$(cat examples/automation.txt)"
```

It needs web search and fetch, and `gh` to read your code.

## License

[MIT](../LICENSE)
