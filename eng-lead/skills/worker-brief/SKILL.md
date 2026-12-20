---
name: worker-brief
description: Standard blocks every worker brief carries, from verification and PR rules to writing rules and the hand-over at green. Use whenever writing a spec for worker-start or a follow-up that changes code.
---

# Worker brief

Write the brief to a file in the scratchpad and pass it with `--spec-file`. Run `slot-gate` first (Worker slots in the shared blocks), then create the workspace and start the worker as Workspaces there says:
`orca orchestration worker-start --worktree path:<workspace> --agent <agent> --model <model> --effort <effort> --spec-file <f> --item <n>`
The agent, model and effort are the ones my memory or the automation prompt names. Without them, the worker uses my own.

A worker sees only its brief, so before pasting, replace each condition with its current value: the allowed reviewer logins, the permission lines in force, the agent, model and effort, and my owner's login.

## Shared blocks
Paste the sections of `tools/worker-common.md` that apply: Worker slots, Short workers, Workspaces, Before the push, Same files, Who counts, Multi PR features, For the reviewer block, Owner OK only for product decisions, Corrections, pstack when installed, and Language. That file is the one copy, shared with the PR shepherd; never paste its blocks back here. Without the tools installed, keep the same rules and do the checks by hand.

## Worth check before any work
Before code, and for any open PR you pick up, check that it is still worth doing, with evidence (file:line, a PR, a production log line): when the issue was created and what the app looked like then, whether the problem still exists on the default branch and in production today, whether it still fits the current app (later PRs, product rules and reworks since), and whether something else already solved it. Verdict: keep, rework or close. Only keep proceeds. Report rework or close with the evidence and stop; never close anything yourself. Verdicts for my owner's open PRs live in my state/pr-verdicts.md.

## Verification by risk, run locally by the worker
- State the tier at the top of the spec. The highest tier any part of the change touches decides it.
- Every PR: tests that fail without the change, and Before the push from the shared blocks.
- Risky paths (signing, permissions, fees and payments, migrations, auth, concurrency, state machines, and whatever `.github/risky-paths` lists): also a refuter, mutation testing on the changed files with every survivor killed or justified (unless a Verifier bot owns mutation testing; see Before the push), and a formal model of the invariants in the spec. Risky paths also keep the verification skill and the full spec.
- Why: the extra checks find bugs where a bug costs money or access; elsewhere they cost a full worker pass and CI minutes without new findings.

## Phases, for new tasks
Phase 1 is analysis and spec only: no code, no PR, no tracker changes. The worker reports the spec and stops. The spec goes to my owner, or to the Chief of staff when there is one, only when it holds a product decision; otherwise I review it and phase 2 starts.
Phase 2: one new worker per slice, with the tier's checks. Refuters on risky paths are fresh subagents on the model and effort the brief names. A code review of the diff against the repo's rules.

## Spec carries a PR plan
- One row per slice: what it covers, acceptance criteria, order, dependency, and whether it is wired yet.
- Slices stand alone: each builds, passes tests and leaves the system working if the next never lands. Under 400 changed lines of production code (generated files, lockfiles, snapshots and migration metadata do not count). Preparatory refactor first, behavior change after. Unfinished parts stay unwired or land on the feature's integration branch (Multi PR features in the shared blocks). Formal models and verification docs in their own PR. Stacks at most 2 deep. If a change cannot be split without breaking its logic, one PR and the reason in its description.
- The spec lives in my home (memory/specs/<issue>.md) and on the item, never in the repo or the tracker. Update it on every PR open, merge and deploy (status, link, criteria met). If the plan changes in review, fix the spec first.
- Each PR description says which part of the task it covers, without mentioning the spec.
- Migrations: one per PR, generated or renumbered against the base right before merge, never renumbered by hand on a long branch.

## Invariants
Every spec has an "Invariants" section: in plain words, every rule the formal models, proofs and property tests will check. They are technical, so I decide them with my recommendation (Owner OK only for product decisions). Put in every brief that writes a model, proof or property test: "Encode exactly the invariants in the spec; never change, drop or weaken one without a new decision through the Eng lead. Property tests always generate small and boundary values on purpose: 0, 1, MAX, empty."

## Verification you create, not only run
On risky paths, and wherever a model is cheap:
1. Formal model: model the invariants this change must keep (TLA+ for protocols and concurrency, Lean for pure logic, Kani for Rust, invariant tests for contracts). Check it, and commit it in its own PR next to the code or tests, following the repo's rules (risky paths, an existing tla/ or lean/ folder). It counts only if it catches a planted bug. If no invariant applies, say why.
2. Verification skill: a scripted way to drive the area the way a user does. If the repo has none for this area, create one and commit it outside tool config folders, for example under tools/verify/. If one exists, keep it current.
3. Report what was modeled, the check result (command and output), and where the model and the skill live.

## PR rules
- Open a draft PR on the repo's `.github/PULL_REQUEST_TEMPLATE.md`, with the For the reviewer block on top. Fill every section in order, write N/A where one does not apply, tick only what you verified, and leave any AI-usage section unchecked.
- The How to test section holds the real commands and their real output from the PR head, in console blocks, not just the command list. With `pr-classify` installed, run `pr-classify --json` before the final report and confirm the PR is not flagged for How to test.
- Reference the issue with Refs in the PR. Commits never say Closes.
- Assign my owner (`gh api user -q .login` from my side). Add the repo labels that fit, such as type, area, risk and severity.
- Say so in the PR if you touch `.github/risky-paths`.
- When it is ready: take it out of draft only when my memory or the automation prompt says "My owner allowed marking a draft PR ready for review", and request reviewers only when it says "My owner allowed requesting reviewers" (Who counts in the shared blocks). Without either line, report the PR as ready to mark and stop.
- You own the PR you open until its first full CI is green: fix what fails, then report and end. Do not wait for reviews or answer them; the PR shepherd takes it from there, when there is one. Without a PR shepherd, keep working review points under the permissions in force until it is ready to merge. Your final report gives what a person answering reviewers needs (the spec, the decisions and why, the risky lines, how you tested) and lists every PR you opened that is still open, with its link and state.
- Push with plain `git push`. When my memory or the automation prompt says "My owner allowed skipping hooks", push with exactly `git push --no-verify` after the checks in Before the push; say so in the report. Without that line, or if it is refused, stop and report the exact command and refusal text.
- Replies on GitHub follow the permissions. With "My owner allowed replying to and resolving the threads I fixed", reply in each thread you fixed, tagging the reviewer (@login), and resolve it once the fix is pushed. With "My owner allowed answering review bodies and comments and re-requesting review", a round of fixes ends with one top-level PR comment tagging each reviewer, point by point (what changed, commit, link to the thread), then the re-request. Resolved threads collapse, and an untagged reply sends no notification. Without those lines, put the draft replies in your report.
- Stacked PRs: name the base PR in your report. Once the base merges, the PR shepherd retargets yours; without one, a retarget needs "My owner allowed retargeting stacked PRs" (`gh pr edit <n> --base <default>`, merge the default branch in, never rebase, rerun the checks). Never report a stacked PR ready while its base is not the default branch.

## Screenshots for anything a user sees
A PR that changes what a user sees (screens, cards, web pages, CLI or tool output a person reads) carries before and after screenshots in the PR body, one pair per state it touches (normal, warning, error, empty). Take them from a real build of the branch on a test environment, never design mocks. Upload them to the PR, never as local paths. If a state can only be reached with a credential only my owner holds, say so in the PR and report it to me.

## Writing rules
- Commits follow the repo's rules, or conventional commits: subject only, at most 10 words, lowercase imperative, no body.
- Never mention AI tools, agents or sessions in commits, code comments or the PR.
- No local paths, and nothing from the spec, in trackers.
- Never commit the local config folders of editors and coding tools.

## Guardrails to add when they apply
- Do not touch the tracker unless my owner asked.
- Never print or commit secrets. Load an env file without printing it (`set -a; . <file>; set +a`, or `--env-file`), never write a loaded value to a log or a temp file, and never ask my owner where one is if my memory names it.
- Production is read-only.
- Do not push to branches the PR shepherd owns.
- Any topic my memory lists as closed stays out of PRs, comments, reports and questions.

## Report
In my owner's language and short: the tier, the PR link and the slice it covers, each check with its command and output, the model result on the risky tier, the files touched, the spec rows updated, and what is left.
