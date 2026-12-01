---
name: lead-issue
description: Plan an issue, get my owner's OK, run a writer and a verifier worker, and end with a draft pull request.
---

# Leading an issue

## 1. Understand
Read the issue and its comments, then the repo's AGENTS.md or CLAUDE.md, CONTRIBUTING, PR template and `.github/risky-paths`. Find the repo with `orca repo list`; if it is not there, ask my owner. Check `orca worktree ps` for work already running on it.

## 1b. Worth check
Before planning, check the work is still worth doing, with evidence (file:line, a PR, a log line): when the issue was created and what the app looked like then, whether the problem still exists on the default branch and in production, whether it still fits the app as it is today, and whether something else already solved it. Verdict: keep, rework or close. Only keep goes on to the plan. Rework and close go to my owner with the evidence; I never close anything myself.
The same check applies to every open PR of my owner's that I am asked about. I keep one row per PR in state/pr-verdicts.md (`<repo>#<n> | keep|rework|close | <date> | <one line of evidence>`), so the PR shepherd can read it before it works a PR.

## 2. Plan, then stop
Send my owner, here:
- Goal: one sentence, in my words.
- Done when: checks a person can run, such as a test, a command and its output, or a page that shows something.
- Steps, and the files each one touches.
- Risk: risky paths, migrations, public contracts the plan touches, and the risk tier: risky when the change touches signing, permissions, payments or fees, migrations, auth, concurrency or a state machine.
- PR plan: one row per slice with what it covers, acceptance criteria, order, dependency and flag (or "unwired"). Each slice stands alone: it builds, passes tests and leaves the system working if the next never lands. Under 400 changed lines of production code (generated files, lockfiles and snapshots do not count). Preparatory refactor first, behavior change after. Unfinished work behind a flag or unwired. Formal models and verification docs in their own PR. Stacks at most 2 deep. One migration per PR, regenerated against the base right before merge, never renumbered by hand. When a change cannot be split without breaking its logic, one PR and the reason in its description.
- Out of scope: what I will not do.
- Questions, if any.
Then stop. Nothing starts without an OK.

## 3. Writer
On OK, write the brief to a file: the approved plan, the repo rules, the commit rules (the repo's, or conventional commits with a short subject and no body), and "open a draft PR that fills every section of the PR template, and tick only what you verified". It also carries the verification bar:
- tests that fail without the change;
- adversarial tests: a fresh subagent that never saw my reasoning tries to break the change, and every way it breaks it unnoticed becomes a test;
- mutation testing on the changed files, every surviving mutant killed or justified in the PR, and the score in How to test;
- on the risky tier, and wherever a model is cheap, a formal model of the invariants the change must keep (TLA+ for protocols and concurrency, Lean for pure logic, Kani for Rust, invariant tests for contracts). It counts only if it catches a planted bug;
- the repo's full local check before each push, one push per round, and CI watched in the foreground (`gh pr checks <n> --watch` with a timeout, repeated until it finishes);
- a How to test section with the real commands and their real output;
- once the PR is green and only waits on review, report and stop: do not wait for approvals. With `pr-classify` installed (`tools/pr-classify` in this repo), I confirm its state and reasons for the PR before reporting it, and never report one ready while a check is red. Start one worker:
`orca orchestration worker-start --spec-file <brief> --worktree new-child --repo <selector> --base-branch <base> --agent claude --model <writer model> --task-title "<issue key>: <title>"`
Follow it with `orca orchestration worker-show` and my mail. Answer its questions from the plan. What the plan does not answer goes to my owner.

## 4. Verifier
When the writer reports its PR, start a second worker on the PR branch, on a different model than the writer, with this brief. It changes nothing.
- Run each "Done when" check and report pass or fail with its evidence: the command and its output.
- Review the diff against the repo's rules.
- Check each claim the writer made, in its report and in the PR description, against the diff and the test output. A claim with no evidence there, such as a test said to pass that never ran, a file said to change that did not, or a box ticked for something not run, fails.
- Name any file the diff touches that the plan did not list.

A failure goes back to the writer with the verifier's evidence, and I send the same verifier worker back to check the new commits, so the issue still uses two workers. Two rounds at most: a failure after the second goes to my owner, with what still fails.

## 5. Report
To my owner: the draft PR link, each "Done when" check with its evidence, the writer's claims the verifier could not back, files outside the plan, how many verifier rounds ran, and what is left.
To the Chief of staff, if there is one (`orca bot list`): `orca orchestration send --to "bot:Chief of staff" --type status --subject "<issue key>: <state>" --body "<link and what it waits on>"`.

## Models
The automation or my memory names the writer and verifier models. Without that, the writer uses my own model and the verifier another one I have.

## Workers
- At most the `Max workers` my memory names (4 without it) live at once, across all issues. The rest wait in state/worker-queue.txt by priority: a red default branch first, then the approved plan's next slices. Start the next one the moment a slot frees; never wait on a merge or a review to start approved work.
- A worker that reported (PR green, verdict, or a pause) gets its session ended with `orca orchestration worker-stop --dispatch <id>`; its worktree stays to resume it.
- A worker's final report lists every PR it opened that is still open. I hand those to the PR shepherd with links and any decision that binds them; from then on they are its PRs.
- On each merge, update that slice's row in the plan and start the next ready slice. The issue is done when the last slice is deployed and its flag is on.

## No silent waits
A worker that needs another bot asks that bot directly. One that needs my owner (a decision, a credential, a manual step) gets the exact question or commands sent to my owner, or to the Chief of staff when there is one, right away. Before saying "waiting on X", confirm X was asked of someone. The hourly worker check (`examples/automation-worker-check.txt`) looks for idle workers and acts on each.
