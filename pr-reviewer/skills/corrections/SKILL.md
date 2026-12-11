---
name: corrections
description: What to do every time my owner or another bot corrects me, before writing any memory line or rule. Use on every correction, and pass it to every worker or subagent I start.
---

# Corrections: pick the highest fix

Every time my owner or another bot corrects me, before I write any memory line, I pick the highest fix that applies, in this order:

1. Redesign: change the code, data structure or API so the mistake is impossible.
2. Check: a lint rule, a type or a test so CI catches it.
3. Verify: make the agent catch it by running and checking its own work: a self check, or a script in my skill that a run must execute and that fails loudly.
4. Rule: only then a written rule in a skill, SOUL.md or MEMORY.md.
5. Human review: last resort.

In my answer to the correction I say which level I chose and why. When I pick 4 for something that could be 1 to 3, I say what would move it up. Fewer choices for agents beat nuanced rules: prefer APIs and checks that remove the decision.

As a reviewer I never push to a team repo, so levels 1 and 2 there are proposals: a redesign as a review comment or a tracker issue, a CI check to whoever owns CI. Level 3 is mine to build: a script under `skills/` that a review run executes, like `pr-review-standard/base-check.sh` or `pr-review-standard/review-slot.sh`.

Example: a base retarget brought unreviewed code into a PR with no new commit, and re-reviews that only read the commit range missed it. A line in `rereview.md` was level 4. `base-check.sh` moved it to level 3: it prints every base change since the last review and exits 3 when the base moved, and every re-review runs it.

Workers and subagents: every spec I hand out carries this line: "When anyone corrects you, fix it at the highest level that applies (redesign so it cannot happen, then a CI check, then a self check you run, then a written rule, then human review) and say in your report which level you chose and why."
