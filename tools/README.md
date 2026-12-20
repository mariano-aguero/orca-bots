# Tools

Scripts the bots share. Each one documents its usage and settings in its header.

| Tool | What it does | Used by |
|---|---|---|
| `worker-common.md` | The blocks every worker spec carries, in one copy: slots, short workers, workspaces, checks before the push, overlapping PRs, who counts, integration branches, the For the reviewer block, when to ask the owner | Eng lead, PR shepherd, Gardener |
| `pr-classify/` | Says whether each of your open PRs is ready, blocked or waiting, with the reasons | PR shepherd, Chief of staff, Eng lead |
| `gh-changed.sh` | Precheck: starts a scheduled run only when a read-only command's output changed | every scheduled bot |
| `automation-gate.sh` | Precheck: skips a run when the machine is overloaded or the same automation ran within a gap | every scheduled bot |
| `slot-gate` | Says yes or no to a new worker under a cap of live workers shared by several bots, a load limit and a pause file, with optional per-bot limits | Eng lead, PR shepherd, Pull request reviewer |
| `stack-check` | Flags your stacked PRs whose base PR already merged or closed, so they get retargeted before anyone calls them ready | PR shepherd, Eng lead |
| `reviewers` | Requests the reviewers a PR needs from a per-repo config, plus one more when a changed file matches a path rule | PR shepherd, Eng lead |
| `rerequest` | Re-requests review and checks on GitHub that the request landed | PR shepherd, Eng lead |
| `weakened-check` | Blocks a push that weakens verification (skipped or focused tests, loosened checks) unless the owner approved it | PR shepherd, Eng lead |
| `overlap-check` | Lists open PRs that touch the same files as the current branch, yours and your teammates' apart | PR shepherd, Eng lead |
| `connectors-off` | Starts a worker's workspace without the connectors, MCP servers and tools it never uses | every bot that starts workers |
| `scratch-workspace` | A workspace of its own for a worker with no repo, never a bot home | every bot that starts workers |
| `context-size` | Tells a worker when its context is big enough to hand over to a new one | workers |
| `test-capped` | Runs only the given test files, with at most 2 worker processes | workers |
| `mutation-lock` | Runs a mutation testing command in one of two machine-wide slots | workers, Verifier |
| `playbook-check` | Read-only check of every bot's SOUL.md and skills: frontmatter, missing skills, rules copied across bots, sizes | you, after editing a bot |

## Install

Copy them to one folder and point the bots there, so every bot uses the same copy:

```sh
mkdir -p ~/.local/share/orca-bots-tools
cp -R tools/* ~/.local/share/orca-bots-tools/
cp tools/reviewers.example.conf ~/.local/share/orca-bots-tools/reviewers.conf
```

The skills name these tools as `tools/<name>`. Tell each bot once where you installed them, so it reads `<tools>` as that folder.

- `slot-gate` reads `SLOT_CAP`, `SLOT_BOTS`, `SLOT_LIMITS`, `SLOT_BOT`, `SLOT_MAX_LOAD` and `SLOT_HOLD`. For example `SLOT_BOTS="Eng lead,PR shepherd,Pull request reviewer" SLOT_LIMITS="Pull request reviewer=1"` keeps at most one review running inside the shared cap. The Pull request reviewer's `review-slot.sh` calls it through `SLOT_GATE`.
- Pause every bot: `touch ~/.local/share/orca-bots-tools/HOLD-ALL`. `slot-gate` says no while it exists. To stop scheduled runs too, start each automation's precheck with `test ! -e ~/.local/share/orca-bots-tools/HOLD-ALL &&`. Delete the file to resume.
- `stack-check` takes the repos as arguments or from `STACK_REPOS`.
- `reviewers` reads `reviewers.conf` next to it, or `REVIEWERS_CONF`. Edit the example with your repos, people and path rules.
- `weakened-check` needs Node. An owner approval is a file `approvals/<repo>__<branch>.txt` next to it; run `./weakened-check.test.sh` after any change to it.
- `connectors-off` reads `CONNECTORS_OFF_MCP` (local MCP server names workers never use) and `CONNECTORS_OFF_PLUGINS` (plugin ids to turn off), both space separated. It refuses a bot home (`BOTS_DIR`, `~/.orca/bots` by default) and a folder where git does not ignore `.claude/settings.local.json`.
- `scratch-workspace` reads `SCRATCH_BASE` (the empty repo, `~/orca/scratch-base` by default) and `SCRATCH_WORKSPACES` (where Orca puts its worktrees).
- `context-size` reads `CONTEXT_LIMIT` (150000 by default).
- `mutation-lock` reads `MUTATION_MAX_LOAD` (4 per CPU by default) for its second slot.
- `playbook-check` reads `BOTS_DIR` and `TOOLS_DIR`. `--no-orca` skips the checks against `orca bot list` and `orca automations list`. Exit 1 means at least one ERROR.
