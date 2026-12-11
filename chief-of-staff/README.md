# Chief of staff

[![Orca](https://img.shields.io/badge/Orca-bot-1f6feb)](https://github.com/stablyai/orca)
[![Last commit](https://img.shields.io/github/last-commit/mariano-aguero/orca-bots/main?path=chief-of-staff)](https://github.com/mariano-aguero/orca-bots/commits/main/chief-of-staff)
[![Mode](https://img.shields.io/badge/mode-read%20and%20hand%20off-lightgrey)](#install)
[![Trigger](https://img.shields.io/badge/trigger-schedule-8250df)](#install)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](../LICENSE)

An Orca bot that starts your day with one short plan: issues assigned to you, pull requests waiting on your review, your own open pull requests, next steps from your meetings, and what the other bots reported. You answer in its chat, and it hands the work you approve to the bot that owns it. In the evening it reports what moved and what is stuck.

## Files

- `SOUL.md`: who the bot is, what it reads, which bot gets which work, and what it may never do.
- `skills/triage/SKILL.md`: the procedure. Morning plan, hand-offs after your OK, and the evening report.
- `skills/pr-status/SKILL.md`: where your PRs stand, which feedback nobody answered, and who holds each PR.
- `tools/feedback-audit.py`: the read-only audit behind it.
- `skills/eng-lead-handoff/SKILL.md`: what every hand-off to the Eng lead carries: spec first, a worth check, verification by risk, invariants you approve, and PRs that stand alone.
- `skills/linear-status-sync/SKILL.md`: checks your Linear issues against the PRs behind them and proposes state changes for your OK.
- `examples/automation-morning.txt` and `examples/automation-evening.txt`: the two automation prompts.
- `examples/automation-flow-watch.txt`: an hourly watch that finds stalled work and hands it off.
- `examples/automation-flow-metrics.txt`: a weekly report on how PRs flow.

## Install

Create a bot in Orca named `Chief of staff`, then from this folder:

```sh
BOT=$(dirname "$(grep -l '"name": "Chief of staff"' ~/.orca/bots/*/bot.json)")
cp "$BOT/SOUL.md" "$BOT/SOUL.md.bak"
cp SOUL.md "$BOT/SOUL.md"
mkdir -p "$BOT/skills" "$BOT/tools"
cp -R skills/* "$BOT/skills/"
cp tools/feedback-audit.py "$BOT/tools/"
```

Then add the two automations:

```sh
orca automations create --bot "Chief of staff" --name "Morning triage" \
  --trigger "30 8 * * 1-5" --runs-in new --results-to chat \
  --prompt "$(cat examples/automation-morning.txt)"
orca automations create --bot "Chief of staff" --name "End of day" \
  --trigger "0 18 * * 1-5" --runs-in new --results-to chat \
  --prompt "$(cat examples/automation-evening.txt)"
```

It reads Linear and Granola through a connector or the MCP servers your agent setup has. Hand-offs go to the bots named `Eng lead` and `PR shepherd` in this repo, through Orca mail.

## Flow watch and metrics

Two optional automations. The flow watch runs hourly and lists what stalled, with the bot that owns each: a PR with a red check, a conflict or an unanswered point and nobody on it, a worker that only waits while it holds a slot, a red default branch. It ends with NO_REPLY when nothing stalled. To let it hand stalls off by itself, change the last line of the prompt to "Allowed: my owner allowed handing stalls to the owning bot". The metrics report runs weekly and measures time to merge, PR size, review rounds and stack depth, so you can tell whether a rule change helped.

```sh
orca automations create --bot "Chief of staff" --name "Flow watch" \
  --trigger "0 * * * *" --runs-in new --results-to chat \
  --precheck "$HOME/.local/bin/automation-gate flow-watch <max_load> 40" \
  --prompt "$(cat examples/automation-flow-watch.txt)"
orca automations create --bot "Chief of staff" --name "PR flow metrics" \
  --trigger "15 8 * * 1" --runs-in chat --results-to chat \
  --prompt "$(cat examples/automation-flow-metrics.txt)"
```

The precheck is `tools/automation-gate.sh` from this repo. Both prompts and the `pr-status` skill use `pr-classify` from `tools/pr-classify` when it is installed.

## Settings

| Line in the prompt | Meaning |
|---|---|
| `Allowed reviewers: @a, @b` | whose feedback counts in the audit and the flow watch |
| `Repos: <owner/repo>, ...` | where the flow watch checks the default branch |
| `GitHub owner`, `Team` | what the weekly metrics cover |

## Standup

With `Standup: <language>` in the morning prompt, the plan ends with a Yesterday / Today / Blockers block in that language, grouped by repo and ready to paste in your team's standup. It replaces the [Daily standup notes](../standup-notes/) bot, so the same sources are not read twice each morning. Leave the line out to keep the plan alone.



## License

[MIT](../LICENSE)
