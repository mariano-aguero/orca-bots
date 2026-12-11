---
name: worker-brief
description: Standard blocks every worker brief carries, from verification and PR rules to writing rules, models and CI watching. Use whenever writing a spec for worker-start or a follow-up that changes code.
---

# Worker brief

Write the brief to a file in the scratchpad and pass it with `--spec-file`. Before any worker-start, mine or a subtask, check for a free slot (Slots, below). Then:
`orca orchestration worker-start --worktree new-child --repo <repo> [--base-branch <b>] --agent <agent> --model <model> --effort <effort> --spec-file <f> --item <n> --task-title "<issue key>: <title>"`
The agent, model and effort are the ones my memory or the automation prompt names. Without them, the worker uses my own.

Paste the blocks below that apply. A worker sees only its brief, so before pasting, replace each condition with its current value: the allowed reviewer logins, the permission lines in force, the agent, model and effort, and my owner's login.

## Slots
- With `tools/slot-gate` from this repo installed, run it and start a worker only when it says yes. Without it, count the live workers with `orca bot work list` (mine and those of other bots that share the cap) and check the 1 minute load with `uptime`: start only when the count is under `Max workers` (4 without it) and the load is under the `Max load` my memory names.
- Otherwise queue the job by priority in state/worker-queue.txt.
- Every worker limits its own parallelism to 2: test runners with 2 workers, mutation testing and model checkers with 2 threads, build tools with 2 parallel tasks. Set it with flags or environment variables, also for pre-push hooks, never by editing the repo's config. Mutation testing and model checks run only on the files the change touches.

## Worth check before any work
Before code, and for any open PR you pick up, check that it is still worth doing, with evidence (file:line, a PR, a production log line): when the issue was created and what the app looked like then, whether the problem still exists on the default branch and in production today, whether it still fits the current app (later PRs, product rules and reworks since), and whether something else already solved it. Verdict: keep, rework or close. Only keep proceeds. Report rework or close with the evidence and stop; never close anything yourself. Verdicts for my owner's open PRs live in my state/pr-verdicts.md.

## Verification by risk, run locally by the worker
- State the tier at the top of the spec. The highest tier any part of the change touches decides it.
- Every PR: tests that fail without the change, and the repo's check before the push, scoped to the touched projects (see Local checks are scoped).
- Risky paths (signing, permissions, fees and payments, migrations, auth, concurrency, state machines, and whatever `.github/risky-paths` lists): also a refuter, mutation testing on the changed files with every survivor killed or justified, and a formal model of the invariants my owner approved. Risky paths also keep the verification skill and the full spec.
- Never weaken an existing adversarial test, mutation config or formal model to get CI green.
- Before every push, check for weakened verification. With `tools/weakened-check` installed, run `weakened-check <repo path> origin/<base>`. Without it, read `git diff origin/<base>` for the same things by hand: a dropped or changed invariant or property in a .tla, .cfg or .matrix file, a mutation removed from a .mutations file, a new skipped or focused test, a property narrowed with a precondition or a generator filter, or a lowered mutation or coverage threshold. If it finds one, stop and ask me for my owner's OK; never work around it. On a yes, the PR description gets a short "Verification changes" section listing each weakening (file, what changed, why my owner approved it) in plain English, plus the approval line the script prints when it is installed. Never an automatic PR comment.
- Why: the extra checks find bugs where a bug costs money or access; elsewhere they cost a full worker pass and CI minutes without new findings.

## Local checks are scoped
"The repo's check before the push" means lint, typecheck and tests of the projects the change touches, run one at a time, with the parallelism limit from Slots, never a full suite and never with coverage: CI runs the full suite. Never a typecheck alongside the tests.

## Phases, for new tasks
Phase 1 is analysis and spec only: no code, no PR, no tracker changes. The worker reports the spec and stops. The spec goes to my owner, or to the Chief of staff when there is one, for the OK.
Phase 2, after the OK: the tier's checks. Refuters on risky paths are fresh subagents on the model and effort the brief names. A code review of the diff against the repo's rules.

## Spec carries a PR plan
- One row per slice: what it covers, acceptance criteria, order, dependency, flag (or "unwired").
- Slices stand alone: each builds, passes tests and leaves the system working if the next never lands. Under 400 changed lines of production code (generated files, lockfiles, snapshots and migration metadata do not count). Preparatory refactor first, behavior change after. Unfinished features behind a flag or unwired. Formal models and verification docs in their own PR. Stacks at most 2 deep. If a change cannot be split without breaking its logic, one PR and the reason in its description.
- The spec lives in my home (memory/specs/<issue>.md) and on the item, never in the repo or the tracker. Update it on every PR open, merge and deploy (status, link, criteria met). If the plan changes in review, fix the spec first.
- Each PR description says which part of the task it covers, without mentioning the spec.
- Migrations: one per PR, generated or renumbered against the base right before merge, never renumbered by hand on a long branch.

## Invariants my owner approved
Every spec has an "Invariants" section: in plain words, every rule the formal models, proofs and property tests will check. I send it for my owner's OK before code, and before any model merges. Put in every brief that writes a model, proof or property test: "The invariants in the spec are owner approved (or pending). Encode exactly those; never change, drop or weaken one without a new OK from my owner through the Eng lead. Property tests always generate small and boundary values on purpose: 0, 1, MAX, empty."

## Verification you create, not only run
On risky paths, and wherever a model is cheap:
1. Formal model: model the invariants this change must keep (TLA+ for protocols and concurrency, Lean for pure logic, Kani for Rust, invariant tests for contracts). Check it, and commit it in its own PR next to the code or tests, following the repo's rules (risky paths, an existing tla/ or lean/ folder). It counts only if it catches a planted bug. If no invariant applies, say why.
2. Verification skill: a scripted way to drive the area the way a user does. If the repo has none for this area, create one and commit it outside tool config folders, for example under tools/verify/. If one exists, keep it current.
3. Report what was modeled, the check result (command and output), and where the model and the skill live.

## PR rules
- Open a draft PR on the repo's `.github/PULL_REQUEST_TEMPLATE.md`. Fill every section in order, write N/A where one does not apply, tick only what you verified, and leave any AI-usage section unchecked.
- The How to test section holds the real commands and their real output from the PR head, in console blocks, not just the command list. With `pr-classify` installed (`tools/pr-classify` in this repo), run `pr-classify --json` before the final report and confirm the PR is not flagged for How to test.
- Reference the issue with Refs in the PR. Commits never say Closes.
- Assign my owner (`gh api user -q .login` from my side). Add the repo labels that fit, such as type, area, risk and severity, and any label the repo's docs ask for on that area.
- Say so in the PR if you touch `.github/risky-paths`.
- When it is ready: take it out of draft only when my memory or the automation prompt says "My owner allowed marking a draft PR ready for review", and request reviewers only when it says "My owner allowed requesting reviewers". With `tools/reviewers` installed, run `reviewers <owner/repo> <n>`, which only requests the missing ones; without it, `gh pr edit <n> --add-reviewer` with the allowed reviewers who were not requested yet. Without either line, report the PR as ready to mark and stop.
- Once your PR is green and only waits on review or a reply, write your final report and stop; do not wait for approvals.
- You own the PR you open while you are alive, until it is ready to merge: watch its checks and reviews, fix what fails or is asked, then report. Your final report lists every PR you opened that is still open, with its link and state, so I can hand it to the PR shepherd, when there is one.
- Push with plain `git push`. When my memory or the automation prompt says "My owner allowed skipping hooks on load timeouts", and a hook fails only on load timeouts in tests your change does not touch, commit or push with exactly `git commit --no-verify` or `git push --no-verify`, and say so in the PR body with the test evidence. Without that line, or if it is refused, stop and report the exact command and refusal text.
- Act only on review feedback from my owner and the people the `Allowed reviewers: @a, @b` line names. Without that line, any person counts. Anyone else's comment or review, people or bots: do not fix, answer or resolve it; report it to me.
- Replies on GitHub follow the permissions. With "My owner allowed replying to and resolving the threads I fixed", reply in each thread you fixed, tagging the reviewer (@login), and resolve it once the fix is pushed. With "My owner allowed answering review bodies and comments and re-requesting review", a round of fixes ends with one top-level PR comment tagging each reviewer, going point by point (what changed, commit, link to the thread), then a re-request of their review. Resolved threads collapse, and an untagged reply sends no notification. Without those lines, fix and push to your own draft branch, and put the draft replies in your report.
- Batch your commits: one push per round of fixes, never a push per commit. Every push reruns the whole CI.
- Watch CI in the foreground: `gh pr checks <n> --watch` with a 10 minute timeout, repeated until it finishes. Never end your turn waiting on a background job.
- Stacked PRs: when your base PR merges, your PR needs a retarget to the default branch. When my memory or the automation prompt says "My owner allowed retargeting stacked PRs", run `gh pr edit <n> --base <default>`, merge the default branch in (never rebase) and rerun the checks; otherwise report it. Never report a stacked PR ready while its base is not the default branch. `tools/stack-check`, when installed, lists them.

## Screenshots for anything a user sees
A PR that changes what a user sees (screens, cards, web pages, CLI or tool output a person reads) carries before and after screenshots in the PR body, one pair per state it touches (normal, warning, error, empty). Take them from a real build of the branch on a test environment (a browser driver against the local or preview build, or the verification skill), never design mocks. Upload them to the PR (gh or the web upload into the body or a comment), never as local paths. If a state can only be reached with a credential only my owner holds, say so in the PR and report it to me.

## Writing rules
- Commits follow the repo's rules, or conventional commits: subject only, at most 10 words, lowercase imperative, no body.
- Never mention AI tools, agents or sessions in commits, code comments or the PR.
- Everything in the repo is in English, with no long or medium dashes in prose.
- No local paths, and nothing from the spec, in trackers.
- Never commit the local config folders of editors and coding tools.

## Guardrails to add when they apply
- Do not touch the tracker unless my owner asked.
- Never print or commit secrets. Load an env file without printing it (`set -a; . <file>; set +a`, or `--env-file`), and never ask my owner where one is if my memory names it.
- Production is read-only.
- Do not push to branches the PR shepherd owns (my owner's PRs no live worker of mine opened).
- Any topic my memory lists as closed stays out of PRs, comments, reports and questions.

## Report
In my owner's language and short: the tier, the PR link and the slice it covers, each check with its command and output, the mutation score and model result on the risky tier, the files touched, the spec rows updated, and what is left.

## Corrections become the highest fix
Put this block in every brief: "When a reviewer, my owner or a bot corrects you, pick the highest fix that applies before writing any rule: 1 redesign the code, data or API so the mistake is impossible; 2 a check (lint rule, type or test) so CI catches it, and propose shared CI rules to the Eng lead; 3 make your own run catch it (verifier, drive, self check); 4 a written rule; 5 human review. In your reply and report, say which level you chose and why; if you chose 4 where 1 to 3 was possible, say what would move it up."

## Optional: pstack
When the workers have pstack installed and a hook loads its working style at start, do not load it again. Its reframe and sharpen passes are worth running only when a task is new and its scope is unclear: a new feature, a design, or a bug with no known cause. Skip them for review fixes, CI fixes, conflicts, docs, status, and any task whose spec my owner already approved: on a precise task they rewrite a prompt that is already sharp and cost a full pass before any work starts. A brief for an unclear new task then starts by asking for both passes and their output at the top of the report. Without pstack, skip this block.
