# Gardener

[![Orca](https://img.shields.io/badge/Orca-bot-1f6feb)](https://github.com/stablyai/orca)
[![Last commit](https://img.shields.io/github/last-commit/mariano-aguero/orca-bots/main?path=gardener)](https://github.com/mariano-aguero/orca-bots/commits/main/gardener)
[![Mode](https://img.shields.io/badge/mode-never%20merges-lightgrey)](#how-a-cleanup-run-works)
[![Trigger](https://img.shields.io/badge/trigger-request%20or%20schedule-8250df)](#install)
[![Trackers](https://img.shields.io/badge/issues-GitHub%20%7C%20Linear-5e6ad2)](#settings)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](../LICENSE)

An Orca bot that keeps your repos tidy in two modes, and never merges anything.

- Mode 1, cleanup: removes comments that carry nothing, dead code, legacy APIs and tests proven obsolete, and audits one more area per run in rotation: unused dependencies, lint directives, flaky tests and stale TODOs. It opens small PRs against an integration branch for each run, so a person reviews every removal and decides when it reaches the base branch.
- Mode 2, layered audit: report only. It checks each layer of a repo's safety net (shape, static analysis, tests, formal, runtime, loop, agent judgment), says what exists, what is missing and what is worth adding, and ends with a ranked list, cheapest win first.

## How a cleanup run works

```mermaid
flowchart LR
  base["base branch"] --> gc["chore/gc-&lt;date&gt;"]
  gc --> c1["PR: remove comment slop (app A)"]
  gc --> c2["PR: remove dead code (app A)"]
  gc --> r1["PR: risky paths, human review"]
  c1 & c2 & r1 -. "you merge" .-> gc
  gc -. "you merge" .-> base
```

1. Picks the scope: what changed on the base branch since the last cleanup, plus the one app with the most comments that nobody cleaned in 90 days.
2. Classifies every comment, and proves any code or test it removes is unused.
3. Audits the next area in the rotation, recorded in its memory per repo.
4. Runs lint, typecheck, test and build. A PR whose checks fail is never opened.
5. Opens up to six PRs against the run's integration branch, and files an issue for every workaround it found.
6. Reports what it opened, what it left out and why.

## What it removes and what it keeps

| Kind | Action |
|---|---|
| Tautology: restates the code | Delete |
| Stale: no longer matches the code | Delete |
| Process marker: "Flow 2b", "step 3.5", task numbers | Delete |
| Outdated fact in a useful comment | Correct it when the code proves the value, else list it as a follow-up |
| Excuse: justifies a workaround or hack | Delete, and file an issue to fix the workaround |
| Constraint, quirk or invariant the code does not show | Keep |
| TODO and FIXME | Keep, unless the code proves its subject gone |
| Code with no references, outside any public API or wiring | Delete, with the proof in the PR |
| Tests of removed code, duplicates, or tests that assert nothing | Delete |
| Dependency nothing imports and no script or config needs | Delete (rotation) |
| `eslint-disable` or `@ts-ignore` that is no longer needed | Delete (rotation) |
| Flaky test, by reruns on the base branch | Issue with the runs; fix only when the cause is clear, never by retries or skips (rotation) |
| TODO older than 180 days that still holds | Listed in an issue (rotation) |

Code that moves money, holds keys or migrates data (`risky`) always gets its own PR for a human review, plus mutation testing on its changed files and a refuter pass that tries to show the removal changes behavior. If the repo has a formal model of those files, it runs too.

## How an audit works

The audit reads a fresh read-only worktree and never changes code. Before calling anything missing it looks for what already exists (CI workflows, lint rules, formal models, verification tools, agent instruction files) and cites the paths. Each item is ranked by the highest fix that fits: redesign, a CI check, a self check, a written rule, human review. The report goes to the chat that asked, or where the automation prompt says. Comparing CI and tests with peer projects is left to the Researcher's `ci-benchmark` skill, so the two bots do not repeat each other.

## Files

- `SOUL.md`: who the bot is, its settings, what it reports and what it may never do.
- `skills/cleanup/SKILL.md`: the procedure. Scope, comment classification, dead code proof, rotating area, PR split, verification.
- `examples/automation.txt`: a cleanup (mode 1) prompt with every setting.
- `skills/audit/SKILL.md`: the audit procedure. Layers, what already exists, ranking, delivery.
- `examples/audit.txt`: an audit (mode 2) automation prompt.

## Install

Create a bot in Orca named `Gardener`, then from this folder:

```sh
BOT=$(dirname "$(grep -l '"name": "Gardener"' ~/.orca/bots/*/bot.json)")
cp "$BOT/SOUL.md" "$BOT/SOUL.md.bak"
cp SOUL.md "$BOT/SOUL.md"
mkdir -p "$BOT/skills" && cp -R skills/* "$BOT/skills/"
```

Orca links every `skills/<name>/SKILL.md` in the bot's folder when a chat starts. You can run it by hand: ask in its chat for a cleanup or an audit of a repo, with the settings below. To run it on a schedule instead, add the automations per repo. Copy `examples/automation.txt`, fill in your repo, and run:

```sh
orca automations create --bot "Gardener" --name "Cleanup your-repo" \
  --trigger "0 9 * * 4" --runs-in new --results-to chat \
  --prompt "$(cat automation.txt)"
```

For a monthly audit, copy `examples/audit.txt`, fill in the repo, its Orca id and the model, and run:

```sh
orca automations create --bot "Gardener" --name "Monthly audit your-repo" \
  --trigger "0 14 3 * *" --runs-in new --results-to chat \
  --prompt "$(cat audit.txt)"
```

Give each repo its own day, so two runs never compete for the same machine. To skip a run when the machine is busy, add the precheck from `tools/automation-gate.sh`, as the root README shows.

Add `--model <id>` to pin the model, and `--disabled` to create it without scheduling runs yet.

Issues found during a cleanup are drafted in the report and filed only after you approve them. To let it file them itself, add "My owner allowed filing cleanup issues" to the prompt.

Try it first with a dry run: send the bot the same prompt with "Do not push, open PRs or file issues; report what you would do." It does the whole cleanup in a local worktree and leaves it for you to inspect.

## Settings

| Setting | Meaning | Default |
|---|---|---|
| `repo` | GitHub `owner/name` and its Orca repo id | required |
| `base` | branch the cleanup starts from | the repo's default branch |
| `risky` | globs that always get a separate PR | `.github/risky-paths`, or none |
| `issues` | `github` or `linear:<team key>` | `github` |
| `max_prs` | most PRs per run | 6 |

## License

[MIT](../LICENSE)
