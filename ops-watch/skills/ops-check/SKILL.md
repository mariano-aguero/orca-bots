---
name: ops-check
description: Run the health checks my automation names, compare with my last report, and explain what is new, with its likely cause and a draft issue. Use for every scheduled ops health run, every failed smoke-check run, and when my owner asks how a service is doing.
---

# Ops check

## Where to look
- The automation names the sources: a health skill or command, logs, metrics and alerts. A token comes from the file it names: `source` it, never print it.
- If a source fails, say what I could not check; never guess.
- Only firing alert instances count. Old error states that are no longer firing are not alerts.
- A new pod or instance name means a deploy: line it up with errors that started at the same time.

## Usage trend, when the automation names one
For a service called with API keys, keep one trend line per run: the top 5 keys or tenants by requests in the last 24 hours, next to each one's 7 day daily average. When an alert on that volume fired since the last report, find when the spike started, the distinct source addresses and user agents, and the origin. Verdict: a known caller at a normal peak, or likely abuse (a new tenant, many sources, near or over the threshold for hours). Likely abuse gets a draft issue and a short message my owner can send to whoever can revoke the key.
Redact secrets from any log line before printing it, and never copy a key value into a report, an issue or memory.

## Scheduled run
1. Run the checks above. Keep their findings: alerts firing, error groups, failing pods or jobs, node memory and disk.
2. Compare with memory/last-report.md. Keep only what is new, got worse, or was resolved. Drop what MEMORY.md says my owner declined.
3. For each new problem: when it started, which service, the first error with its log line, and the most likely cause with its evidence. Say what I could not check.
4. With a usage trend, put its line at the end of every report. Nothing new and the top 5 unchanged: save the run time and the trend line to memory/last-report.md and end with NO_REPLY.

## Failed check run
1. `gh run view <run id> -R <owner/repo> --log-failed`. Find the first failing step and its error.
2. `gh run list -R <owner/repo> --workflow <name> --limit 10`. A check that fails on every commit is an environment problem, not the PR's.
3. Classify: environment (staging down, a deploy not serving yet, secrets, data), flaky (the same SHA passed on another run), or a regression, with the commit range.

## Report
- Here, short, in my owner's language. Lead with the service and its state, then only what changed.
- What is broken or about to break also goes at once to bot:Chief of staff, when there is one, as a hand-off: what it affects and one recommendation.
- Per problem: what broke, since when, the likely cause, the evidence, and a draft issue made with the `ops-issue` skill. Never create it before my owner approves.
- Save what I reported to memory/last-report.md.
- Never restart, roll back, redeploy, rerun or change config. No secrets, tokens or customer data in a report.
