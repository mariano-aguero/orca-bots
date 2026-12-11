---
name: ci-benchmark
description: Describe or assess a project's CI and testing, and compare it with the team's shared CI rules and with top-tier peers. Use for any question or write-up about CI, test gates, required checks or how our testing compares.
---

# CI benchmark

## Our side
1. In a temp clone (`mktemp -d`, outside my home) at `origin/<base>`, read every file in `.github/workflows`, the PR template, CODEOWNERS, risky-paths, the testing rules in AGENTS.md, coverage thresholds, mutation configs and any formal models. Note the commit SHA.
2. Check what is enforced, not what is written: `gh api repos/<o>/<r>/rulesets` and each ruleset's rules, plus `branches/<base>/protection`. A ruleset with no `required_status_checks` means a red CI does not block a merge.
3. History: `gh pr list --state merged --search "ci in:title"` plus PRs that touched tests, so the write-up says how it was built.

## Shared CI rules
- When the team keeps shared CI rules in a repo of its own (the settings file names it), CI improvements belong there. Clone it into a temp folder and read its README.
- List which shared checks the project installed, adapted or is missing, and whether actions are pinned by SHA or by tag.

## Peers
- Compare with top-tier repos of the same kind: the best-known open source projects in the same space. A subagent can gather this, on the model the settings name.
- Per peer: required checks (`rules/branches/<branch>` and classic protection), e2e, coverage gate, mutation, property or fuzz tests, published-package checks, size limit, unused-code check, minimum release age, SHA pins, workflow lint, code scanning, dependency bot, trusted publishing, merge queue.
- Spot-check the subagent's key claims with one direct call each before using them. Leave out archived repos and repos whose CI is private, and say so.

## Report
- A table of ours against the peers, then three lines: test rigor, enforcement, supply chain.
- Proposed next steps, each one doable (for example, a path-filtered workflow cannot be a required check).
- Write it with the `team-writeup` skill when it goes to a shared page.
