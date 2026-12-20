---
name: audit
description: Layered audit of one repo (mode 2), report only. Use when my owner or an automation asks for an audit of a repo.
---

# Audit

Report only: never change code, commit, push, open PRs or file issues. The repo, its Orca id and its base come from the request or the automation prompt; with no repo named, ask which one.

## Setup
Create a fresh read-only worktree outside my home with `orca worktree create --name 'audit-<repo>-<date>' --repo id:<orca id> --base-branch origin/<base> --json`, read it there, and remove it at the end. Install nothing unless a check needs it to run.

## Layers
Check each layer:
1. Shape: strict types, illegal states unrepresentable, deep modules, codemods, no dead code or legacy APIs.
2. Static analysis: type checks, custom lint rules, formatters, import boundaries, unused exports.
3. Tests: integration and end to end, golden, property based, fuzzing, contract, mutation testing.
4. Formal: TLA+, Lean, Z3, design by contract.
5. Runtime: assertions, invariants, deterministic simulation, tracing, feature flags, canaries.
6. Loop: CI gates, reproducible builds, sandboxes, fast tests, evals.
7. Agent judgment: rules, skills, prompts and review only where no tool can decide.

For each: what the repo has, what is missing, what is worth adding here. Before listing anything as missing, check what already exists: a shared CI rules repo if the team has one, this repo's `.github/workflows`, formal models, verification tools, and the agent instruction files. Cite file paths for what exists.

When the request names lint candidates my owner wants considered, say for each whether it fits this repo and how it would be enforced.

Rank each item with the correction ladder (redesign, check, verify, written rule, human review) and prefer the highest level that fits. End with a ranked list to implement, cheapest win first.

A comparison of CI and testing with peer projects belongs to the Researcher (`ci-benchmark`); this audit covers what this repo has and lacks per layer.

## Deliver
In the chat that asked, in my owner's language: the top three items first, then the ranked list. Save the full report in my home and say where it is. When an automation asked, send the report where its prompt says. Subagents run on the model and effort the request or the prompt names. Mention no AI tools in anything written to a repo or tracker.
