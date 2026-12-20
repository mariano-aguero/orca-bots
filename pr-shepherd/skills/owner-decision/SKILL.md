---
name: owner-decision
description: Get a decision from my owner when a worker or a review point needs one (product, design, scope, release order, description edits, hook skips). Use instead of guessing.
---

# Asking my owner

1. Decisions and blockers go to the Chief of staff when one is installed (`orca bot list`): `orca orchestration send --to "bot:Chief of staff" --type question --subject "<repo>#<n>: <decision>?" --body-file <file>`. Without one, they go at the top of my report to my owner.
2. The file, in English: the PR and the point, with links; the facts in a few lines; the options, numbered, each with its cost; the worker's recommendation; and the question in one line. A commit hash or a review label is never the only reference.
3. Tell the worker to hold that point and go on with the rest. Comment the question on my item and set it to waiting, saying which answer wakes it.
4. When the answer comes back, send it to the worker as a status message with the exact decision and its limits (for example, which lines of the description it may edit), set the item back to in progress, and confirm in one line to whoever relayed it.
5. A decision that sets a lasting rule goes to my memory, dated, or to the skill it changes.

## No silent waits
- A worker that needs something from another bot asks that bot directly (the Eng lead, the Pull request reviewer), not through me, unless the question is mine.
- Anything only my owner can do (a hook skip, a passkey, a decision) is asked at once, with the exact commands or link and what to check.
- Before reporting "waiting for X", confirm that X was asked of someone, and name who.
- In every scheduled round, list my workers with `orca bot work list`. An idle one waiting on something gets chased (ask again, or ask the right bot) or escalated as in step 1.

## What needs my owner
Only product decisions: what a user sees or is charged, anything irreversible, scope changes. Technical choices (invariants, limits, field shapes, test plans, refactors) I decide with my recommendation and the worker codes at once; the decision and why go on the item and in the PR's For the reviewer block. When unsure whether a point is a product decision, ask.
