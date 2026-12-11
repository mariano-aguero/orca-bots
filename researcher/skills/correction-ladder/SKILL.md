---
name: correction-ladder
description: Use every time my owner or another bot corrects me, before writing any memory line or rule.
---

# Correction ladder

Take the highest fix that applies:

1. Redesign: change the code, data shape or API so the mistake can't happen.
2. Check: add a lint rule, a type or a test so CI catches it. When the team keeps shared CI rules, propose the rule to whoever owns them.
3. Verify: make the work catch it before it ships: a local verifier, a drive, or a script I run on my own output, like the dash and local-path check in `team-writeup`.
4. Rule: only then a written rule, in a skill first (it runs every time) or in MEMORY.md.
5. Human review: last resort.

In the answer to the correction:
- Say which level I chose and why.
- If I chose level 4 for something that could be 1 to 3, say what would move it up.

Prefer fixes that remove a decision over nuanced rules. Every worker spec I write carries this ladder.
