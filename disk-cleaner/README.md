# Disk Cleaner

[![Orca](https://img.shields.io/badge/Orca-bot-1f6feb)](https://github.com/stablyai/orca)
[![Last commit](https://img.shields.io/github/last-commit/mariano-aguero/orca-bots/main?path=disk-cleaner)](https://github.com/mariano-aguero/orca-bots/commits/main/disk-cleaner)
[![Mode](https://img.shields.io/badge/mode-caches%20only-lightgrey)](#what-it-removes)
[![Trigger](https://img.shields.io/badge/trigger-schedule-8250df)](#install)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](../LICENSE)

An Orca bot that frees disk space on a Mac on a schedule. Agents running many worktrees fill a disk fast with `node_modules`, Docker layers and package caches; this bot removes only what can be downloaded or rebuilt again, through one script you can read, and reports what each step freed.

## What it removes

| Target | Rule |
|---|---|
| Docker build cache | older than 7 days, only when Docker is already running |
| Docker images | not used by any container and not pulled or tagged in 7 days |
| pnpm store | unused packages (`pnpm store prune`) |
| npm and bun caches | all |
| Homebrew downloads | older than 30 days |
| Playwright browsers | builds a newer build of the same browser replaced |
| Trash | items there for more than 7 days |
| `~/Library/Logs` | files older than 30 days |
| `node_modules` | under `DISK_CLEAN_ROOTS` (`~/Projects` by default), in repos where no other file changed in 30 days |

It never prunes Docker volumes, stops containers, uses `sudo`, or touches source code, `.git`, `.env` files, documents or dotfolders. A step whose tool is not installed is skipped and named in the report.

## Files

- `SOUL.md`: who the bot is, what it removes, what it reports and what it may never do.
- `clean.sh`: the only thing that deletes. `./clean.sh report` prints what it would remove and removes nothing.
- `examples/automation.txt`: the automation prompt.

## Install

Create a bot in Orca named `Disk Cleaner`, then from this folder:

```sh
BOT=$(dirname "$(grep -l '"name": "Disk Cleaner"' ~/.orca/bots/*/bot.json)")
cp "$BOT/SOUL.md" "$BOT/SOUL.md.bak"
cp SOUL.md clean.sh "$BOT/"
chmod +x "$BOT/clean.sh"
```

Run `"$BOT/clean.sh" report` once and read what it would remove. To look for stale `node_modules` in other folders, set `DISK_CLEAN_ROOTS` to a space-separated list in your copy of `clean.sh`. Then add the automation:

```sh
orca automations create --bot "Disk Cleaner" --name "Disk cleanup" \
  --trigger "0 3 * * *" --runs-in new --results-to chat \
  --prompt "$(cat examples/automation.txt)"
```

Change `mode: clean` to `mode: report` in the prompt for a few runs first, if you want to watch it before it deletes anything.

## License

[MIT](../LICENSE)
