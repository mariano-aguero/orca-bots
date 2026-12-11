# Tools

Scripts the bots share. Each one documents its usage and settings in its header.

| Tool | What it does | Used by |
|---|---|---|
| `pr-classify/` | Says whether each of your open PRs is ready, blocked or waiting, with the reasons | PR shepherd, Chief of staff, Eng lead |
| `gh-changed.sh` | Precheck: starts a scheduled run only when a read-only command's output changed | every scheduled bot |
| `automation-gate.sh` | Precheck: skips a run when the machine is overloaded or the same automation ran within a gap | every scheduled bot |
| `slot-gate` | Says yes or no to a new worker under a cap of live workers shared by several bots, with optional per-bot limits | Eng lead, PR shepherd, Pull request reviewer |
| `stack-check` | Flags your stacked PRs whose base PR already merged or closed, so they get retargeted before anyone calls them ready | PR shepherd, Eng lead |
| `reviewers` | Requests the reviewers a PR needs from a per-repo config, plus one more when a changed file matches a path rule | PR shepherd, Eng lead |
| `weakened-check` | Blocks a push that weakens verification (skipped or focused tests, loosened checks) unless the owner approved it | PR shepherd, Eng lead |

## Install

Copy them to one folder and point the bots there, so every bot uses the same copy:

```sh
mkdir -p ~/.local/share/orca-bots-tools
cp -R tools/* ~/.local/share/orca-bots-tools/
cp tools/reviewers.example.conf ~/.local/share/orca-bots-tools/reviewers.conf
```

- `slot-gate` reads `SLOT_CAP`, `SLOT_BOTS`, `SLOT_LIMITS` and `SLOT_BOT`. For example `SLOT_BOTS="Eng lead,PR shepherd,Pull request reviewer" SLOT_LIMITS="Pull request reviewer=1"` keeps at most one review running inside the shared cap. The Pull request reviewer's `review-slot.sh` calls it through `SLOT_GATE`.
- `stack-check` takes the repos as arguments or from `STACK_REPOS`.
- `reviewers` reads `reviewers.conf` next to it, or `REVIEWERS_CONF`. Edit the example with your repos, people and path rules.
- `weakened-check` needs Node. An owner approval is a file `approvals/<repo>__<branch>.txt` next to it; run `./weakened-check.test.sh` after any change to it.
