# Pull request reviewer

[![Orca](https://img.shields.io/badge/Orca-bot-1f6feb)](https://github.com/stablyai/orca)
[![Last commit](https://img.shields.io/github/last-commit/mariano-aguero/orca-bots/main?path=pr-reviewer)](https://github.com/mariano-aguero/orca-bots/commits/main/pr-reviewer)
[![Mode](https://img.shields.io/badge/mode-read--only%20by%20default-lightgrey)](#install)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](../LICENSE)
[![Topics](https://img.shields.io/badge/verifies-mutation%20%C2%B7%20property--based%20%C2%B7%20TLA%2B-8250df)](skills/pr-review-standard/SKILL.md)

A pull request reviewer bot for [Orca](https://github.com/stablyai/orca). It reviews the PRs you are assigned to, checks the change against the task that asked for it, verifies it by running the code, and drafts inline comments at `Should` or higher, each with a suggested fix. It stays read-only until you allow it to post.

## Files

- `SOUL.md`: who the bot is, what wakes it, what it reports, what it may do once allowed and what it may never do.
- `skills/pr-review-standard/SKILL.md`: the review procedure. Gate, rounds, understanding the task, the review standard, verification scaled by risk, finding validation, comment format, learning and re-review.
- `skills/pr-review-standard/rereview.md`: the re-review after new commits. Interdiff from the last reviewed SHA, a base retarget check, each finding rechecked with the evidence that found it.
- `skills/pr-review-standard/dependabot.md`: the light review for Dependabot PRs. Supply chain checks on the new version, then whether it breaks the repo.
- `skills/pr-review-standard/shepherd.md`: answering the PR shepherd. A second opinion on the review threads it judged invalid, sent back to its inbox without touching GitHub.
- `skills/pr-review-standard/checkout.md`: where the PR code runs. A temporary worktree from your clone, found with `orca repo list` or in the folders the bot's memory maps to each GitHub owner.
- `skills/pr-review-standard/base-check.sh`: prints a PR's base and every base change since a time; exits 3 when the base moved, so a re-review also covers what a retarget brought in.
- `skills/pr-review-standard/review-slot.sh`: says yes or no to starting a review worker. One review checkout at a time, a hold file, a load limit and an optional shared gate across bots.
- `skills/post-review/SKILL.md`: posting on GitHub once allowed. Checks before posting, comment format, pushback, resolving proved threads, approving, and removing the worktree after.
- `skills/backlog-sweep/SKILL.md`: "anything pending?". Goes through review requests, reviewed PRs and items, finishes what the permissions allow, and on request lists stale and superseded PRs with a proposal for each. It replaces a separate backlog bot.
- `skills/corrections/SKILL.md`: what the bot does when it is corrected. It picks the highest fix (redesign, CI check, self check, written rule, human review) before writing any rule.
- `skills/task-intake/SKILL.md`: the opening lines of every worker or subagent spec, and which tasks skip a planning pass.
- `examples/automation-schedule.txt`: the prompt for the scheduled run, which does every review and re-review.
- `examples/automation-mentions.txt`: the prompt for mentions of you on PRs, which only reports.
- `examples/automation.txt`: the prompt for an event-driven setup, if you use that instead of the schedule.
- `examples/precheck.sh`: lists the PRs waiting on your review and the ones you reviewed, for the schedule's precheck.

The soul stays short and stable. The procedure lives in the skills, so it can change without touching the bot's identity. Nothing in these files names a person, an org or a path: the bot finds your clones through Orca or its memory, and acts as you through `gh`.

## How a review runs

1. The scheduled run finds the work with `gh`: new review requests, and reviewed PRs whose head or threads changed. A queued review goes first.
2. Before starting a review it runs `review-slot.sh`. On `no` the PR goes to `state/queue` and waits for the next run.
3. On `yes` it starts one durable Orca worker in a new worktree of your clone, with a spec that says what to review and which checks apply. The worker drafts; it never posts.
4. When the worker reports, the bot checks the drafts, posts them if you allowed it, removes the worktree, and reports to you.

Every PR with code is built and tested, and its new tests must fail without the change. The adversarial implementation and the blind refuter run only for a finding the bot will post as `Must`, or on a risky path (smart contracts, signing and permissions, payments and fees, DB migrations, auth, concurrency, state machines), which also gets mutation testing on the changed files, property-based tests and a formal model of the invariants.

## Install

Create a bot in Orca named `Pull request reviewer`, then from this folder:

```sh
BOT=$(dirname "$(grep -l '"name": "Pull request reviewer"' ~/.orca/bots/*/bot.json)")
cp "$BOT/SOUL.md" "$BOT/SOUL.md.bak"
cp SOUL.md "$BOT/SOUL.md"
mkdir -p "$BOT/skills"
cp -R skills/* "$BOT/skills/"
chmod +x "$BOT"/skills/pr-review-standard/*.sh
```

Orca links every `skills/<name>/SKILL.md` in the bot's folder when a chat starts. The bot runs PR code in a worktree of your own clone. Register the repos you review with `orca repo add --path <path>`, or tell the bot in its chat which folder holds the clones of each GitHub owner, and it keeps that in its memory.

A bot made from Orca's Pull request review template may already have an automation and a `pr-review-checklist` skill. Check with `orca automations list`: if one exists, point it at the prompt below with `orca automations edit <id> --prompt ...` instead of creating a second one, and delete the old skill folder.

## Automations

The scheduled run does all reviews and re-reviews, and finds the work with `gh`, which acts as you. It works without the Orca GitHub app. `tools/gh-changed.sh` and `tools/automation-gate.sh` from this repo make the precheck: the run starts only when there is no hold, the machine is not overloaded, the last run was more than 10 minutes ago, and either a queued review can start or the list of PRs changed.

```sh
install -m 755 ../tools/gh-changed.sh ~/.local/bin/gh-changed
install -m 755 ../tools/automation-gate.sh ~/.local/bin/automation-gate
mkdir -p "$BOT/state" && cp examples/precheck.sh "$BOT/state/" && chmod +x "$BOT/state/precheck.sh"
P="PATH=$(dirname "$(command -v gh)"):$(dirname "$(command -v orca)"):$HOME/.local/bin:/usr/bin:/bin"
orca automations create --bot "Pull request reviewer" --name "PR reviews" \
  --trigger "5,20,35,50 9-19 * * 1-5" --runs-in new --results-to chat \
  --precheck "test ! -e $BOT/state/hold && $P $HOME/.local/bin/automation-gate pr-reviewer <max_load> 10 && { { test -s $BOT/state/queue && $P $BOT/skills/pr-review-standard/review-slot.sh >/dev/null; } || $P $HOME/.local/bin/gh-changed $BOT/state/last $BOT/state/precheck.sh; }" \
  --prompt "$(cat examples/automation-schedule.txt)"
```

Mentions of you on a PR are events. They only report, so they never compete with the schedule:

```sh
orca automations create --bot "Pull request reviewer" --name "Mentions on PRs" \
  --on "github.mentioned in=your-org/your-repo" \
  --runs-in new --results-to chat \
  --prompt "$(cat examples/automation-mentions.txt)"
```

In your copies, set your GitHub owners in `examples/precheck.sh` and in both prompts, the model and effort for every worker and subagent (for example `claude-opus-5-5` at `medium`), and `Allowed reviewers`: the people whose pushback and review feedback the bot answers. Add `Stale days: <n>` to change when the backlog sweep calls a PR stale (14 by default). Pick `<max_load>` above your machine's normal busy load; the root README explains the gate.

With the Orca GitHub app on your repos you can wake reviews with events instead (`github.review_requested`, `github.pr_pushed` and `github.mentioned`, each with `in=`) and `examples/automation.txt` as the prompt. Use events or the schedule for reviews, not both, or two runs can work the same pull request. With events alone, a review that could not start waits in the queue until the next event.

Per-PR review state goes to the bot's `memory/reviews/`, which stays on your machine.

## Load

Reviews run tests, mutation and builds, and several at once can saturate a machine. The bot keeps them in check:

- One review checkout at a time. `review-slot.sh` says no while any worktree of this bot outside its home exists, running or paused, so the bot removes each one right after posting.
- No new worker while the 1 minute load average is at or over the limit: 4 per CPU by default, or `REVIEW_MAX_LOAD` in your copy of the script.
- A `state/hold` file in the bot's folder stops every new start, scheduled or not. Delete it to resume.
- If you run several bots, point `SLOT_GATE` in your copy of the script at a gate shared by all of them. It runs with `SLOT_BOT` set to the bot's name and must print `yes` or `no <reason>`.
- Every worker spec caps test, typecheck, build and mutation runs at 2 processes, one heavy command at a time, on the touched files only.

## Permissions

The bot starts read-only: it drafts and reports, and you post. Each permission is a line you add to your copy of the scheduled prompt, in place of its "Do nothing on GitHub" line:

| To let it | Add |
|---|---|
| Post reviews | "My owner allowed posting reviews on every open pull request, as the post-review skill says: inline comments in one COMMENT review, REQUEST_CHANGES only when there is a Must, no top-level summary." |
| Resolve proved threads | "My owner allowed resolving review threads whose fix I proved, as skills/pr-review-standard/rereview.md says." |
| Answer pushback | "My owner allowed replying to pushback in my threads." |
| Open follow-up issues | "My owner allowed follow-up issues." |
| Approve | "My owner allowed approving, as the post-review skill says." |

Approving needs every finding the bot posted proven fixed or conceded, no `Must`, no unanswered pushback, none of your threads unresolved and green CI. Once the PR has the approvals it needs on the current head, new findings below `Must` become follow-ups and never hold the approval back.

## Rounds

One full review per PR, then only the new range at `Should` or higher, at most 2 rounds, never repeating a point. A third round, and findings outside the diff, go to one non-blocking tracker issue linked once in the PR, created only when you allowed follow-up issues; otherwise they reach you as a draft.

## Comment prefixes

| Prefix | Meaning |
|---|---|
| `Must:` | Blocks the merge: a bug, a security issue, data loss, or the task is not met |
| `Should:` | A real problem that does not block |
| `Optional:` | An alternative worth considering |
| `Question:` | The intent is unclear |
| `FYI:` | Context, no action needed |
| `PO:` | Personal opinion |

The bot posts `Must` and `Should` only. No Nits: minor points stay in the report.

## References

- [Google engineering practices, the reviewer guide](https://google.github.io/eng-practices/review/reviewer/)
- [Palantir, code review best practices](https://medium.com/palantir/code-review-best-practices-19e02780015f)
- [Trail of Bits skills](https://github.com/trailofbits/skills): false-positive checks and property-based testing
- [Kent Beck, augmented coding](https://newsletter.kentbeck.com/p/augmented-coding-beyond-the-vibes)

## License

[MIT](../LICENSE)
