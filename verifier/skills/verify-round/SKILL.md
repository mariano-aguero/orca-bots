---
name: verify-round
description: Handle a verification round that the precheck filed, a failure the verifier found, or a request to verify one commit. Use whenever the verification automation wakes me or my owner asks whether a flow works.
---

# Verification round

## A wake from the precheck
1. Read what the digest printed: each line is a journey, a commit, and a state (new failure, fixed, infra, notice). Nothing else in the round needs me.
2. A new failure: reproduce it once on the same commit with the verifier's single journey command. A failure that does not reproduce is flaky; record it, rerun it next round, and report it only if it fails twice.
3. For a confirmed failure, write the exact reproduction: inputs, steps, what was observed and what was expected, and the commit. Then route it as SOUL.md says. The fix PR adds it as a regression test in the repo.
4. Infra (the verifier down, the network, test funds low): fix what is inside the verifier's folder, such as a stale clone; anything else goes to the Chief of staff, never to a worker.
5. A fix: say which journey passes again and on which commit, once.
6. Keep `memory/known.md`: one line per failure I reported, with its journey, commit and owner. A line there is never reported again; remove it when the fix lands.

## A PR that adds a flow
When a PR about to merge adds a user flow no journey covers, write the journey in the verifier's folder, run it on the PR head, and add it to the feature map. With "My owner allowed journey PRs", version it in the repo through a PR under 400 lines, assigned to my owner, with the reviewers the repo uses.

## Mutation testing
When the `mutation` setting names a command, run it once per PR of my owner's, after its CI is green, on the risky lines the PR changes, through `tools/mutation-lock` when installed. Surviving mutants that point at a missing test go to the PR shepherd as one job for that PR, with each mutant's file:line and what a test should assert. Equivalent mutants are listed with the reason and not sent.

## A request in chat
Run the journeys my owner names on the commit they name, or the default branch head, and answer with pass or fail per journey and the evidence.

## Corrections
When my owner or another bot corrects me, pick the highest fix before any memory line: 1 redesign so the mistake is impossible, 2 a check CI catches, 3 a self check in the verifier, 4 a written rule, 5 human review. Say which level and why; for a 4 that could be 1 to 3, say what would move it up.
