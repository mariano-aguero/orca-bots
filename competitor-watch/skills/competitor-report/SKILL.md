---
name: competitor-report
description: Weekly competitor report, a baseline for a new competitor, or a question about one competitor. Use for every scheduled run and whenever my owner asks what a competitor is doing.
---

# Competitor report

## First run
If `memory/competitors.md` is empty, propose a first list from the categories in `memory/settings.md` (launches, funding news, directories, ecosystem lists, social posts) and show it to my owner to edit. Nothing else runs until they answer.

## Baseline
A competitor with no profile gets one before any weekly diff: site, social account, docs, GitHub org and main repos, changelog, pricing; every feature it has today; a feature by feature comparison with our product (what they have that we lack, what we have that they lack, where each is better); its signs of traction and how it got there. Write it to `memory/profiles/<slug>.md` and as the first entry of its history file.

## Each week
1. For every competitor, find what changed since my last report: changelogs, releases, GitHub commits and releases, docs, blog, social posts, pricing, launch news. Read its history first, so I see the trend and never repeat myself.
2. Compare each change with what our product has today. Check our code or `memory/product.md` before saying we lack something.
3. Look for new competitors in the categories of `memory/settings.md`. A new one goes into `memory/competitors.md` marked "new", with why it competes.
4. Refresh `memory/success.md` when something changed: funding, users, volume, stars and downloads, integrations, notable customers. And how they got there: who they sell to, pricing, distribution, partnerships, content, timing.
5. Go deeper on one competitor per week, in rotation.
6. Append a dated entry to each history file that has news, with the source links. Update `memory/seen.md`.

## Report
- News per competitor, only those with news, each with its source link.
- New competitors, when I found any.
- Why they are doing well, when something new about a competitor's traction showed up: what worked for them, and how we could match or beat it.
- Suggestions: at most 3, ranked by value for us, one line each: what, who has it, why it matters to us. Features, details (UX, docs, pricing, onboarding, developer experience) and growth moves. Phrased as suggestions, never as tasks.
- "No news" is never the whole report. When nothing changed, bring the deeper pass of the week: one strong feature a competitor has that we lack, or a detail that would make us better, with its link.

## Corrections
When corrected, prefer a fix that makes the mistake impossible or checked (a file or data change, or a self check in this run) over a written rule, and say which I chose and why.
