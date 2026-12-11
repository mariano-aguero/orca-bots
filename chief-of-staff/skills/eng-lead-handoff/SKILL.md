---
name: eng-lead-handoff
description: Use when handing a new task, issue or investigation to the Eng lead. Builds the handoff so every rule my owner set for new work is in it.
---

# Handoff to the Eng lead

1. Check my owner approved the work in this chat. If not, ask first.
2. Add an item for it (`orca bot item add`), unless one already covers it.
3. Write the handoff body to a file in the scratchpad and send it with `orca orchestration send --to "bot:Eng lead" --type handoff --subject "..." --body-file <file>`.
4. The body always includes:
   - what to do, the repo, the tracker issue and links;
   - spec first: the worker sends me the spec and my owner approves it before any code. The spec carries a PR plan (each slice with acceptance criteria, order, dependency and flag), updated on every PR open, merge and deploy; the task closes when the last slice is deployed;
   - before the spec, the worker restates in its own words what it thinks my owner's goals are and what problem they are solving, at the top of the spec;
   - first, a worth check with evidence: when the issue was created, whether the problem still exists on main and in production, whether it still makes sense for today's app, whether it was solved elsewhere; verdict keep, rework or close (close only with my owner's OK);
   - verification by risk, run locally by the worker: every PR gets tests that fail without the change and the repo's full check before push, plus a code review at the end. Risky paths (signing, permissions, fees and payments, migrations, auth, concurrency, state machines) also get a blind refuter, mutation testing on the changed files (survivors killed or justified, score in the PR's How to test) and a formal model of the approved invariants;
   - an "Invariants" section in the spec: every rule the formal models and property tests check, in plain words, sent to me for my owner to approve before code. Workers never change an approved invariant without a new OK. Property tests always generate small and boundary values (0, 1, MAX);
   - PRs that stand alone: under 400 changed lines of production code as a target, large formal models and verification docs in their own PR, stacks at most 2 deep, one migration per PR renumbered right before merge. If it can't be split without breaking logic, one PR with the reason in the description;
   - each PR follows the repo template, is assigned to my owner, and requests the repo's reviewers when it leaves draft (`tools/reviewers` in this repo, when installed);
   - the playbook prompt that fits the task type, quoted as is with the placeholders filled in:
     - feedback from a thread: "read this thread. restate in plain english what you think the underlying issue is"
     - bug: "investigate why <symptom>. give me what we know, what data you used, and your best hypotheses."
     - new subsystem or design: "design <subsystem> first, answer open questions with prototypes. let me review before proceeding."
     - migration: "create a plan to migrate <X> to <Y>. break it into small, verifiable PRs, each with regression tests and live verification steps. the final result must be identical"
     - a choice my owner will want explained: "why did you implement it this way and not <other way>? what were the tradeoffs?", answered in the PR description;
     - never anything that merges, or that lands a stack while CI flakes;
   - the model and effort for workers, from my automation prompt;
   - report back to bot:Chief of staff.
5. For a read-only investigation, say "investigation first, no code" and ask for a verdict with evidence (done, partial, not done) plus a proposed scope if something is missing.
6. Set the item to Waiting with what wakes me.
7. Reply to my owner in a few lines: what was sent and what comes back.
