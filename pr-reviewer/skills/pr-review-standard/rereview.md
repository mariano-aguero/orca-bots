# Re-review after the dev pushes fixes

## State kept per PR
After every review, write memory/reviews/<owner>-<repo>-<n>.md, relative to my home folder:
- reviewed head SHA and base SHA
- each finding: id, severity, file:line, the evidence that proved it (command, test, input, expected vs actual output), and whether my owner posted it
- verdict sent to my owner

## When it runs
On new commits or a new review request, re-review when the PR has a state file or my owner has unresolved review threads on it. Otherwise do nothing and end with NO_REPLY.
A PR my owner already approved, with their threads resolved, is closed for me: never re-review it or flag commits that land after the approval. NO_REPLY.

## Steps
1. Collect what to recheck:
   - the findings in the state file that are not yet proved fixed, posted or not;
   - my owner's unresolved review threads: gh api graphql, pullRequest.reviewThreads (isResolved, isOutdated, path, line, comments with author and body), keeping only threads started by my owner.
2. Interdiff from the stored SHA to the new head: git diff <old>..<new>; if history was rewritten, git range-diff <base>..<old> <base>..<new>.
   - Base retarget: always run `sh skills/pr-review-standard/base-check.sh <owner/repo> <n> <time of my last review, UTC>` from my home. Exit 3 means the base moved since then: the PR diff can grow with no new commit, for example when a stacked PR is closed and its child is pointed at main. Work out the commits in <new base>..<head> that no earlier review covered and review that slice too. A commit-range check alone misses it. Any other nonzero exit: the check did not run; say so in the report, never treat it as unchanged. I run it before writing a worker spec and put its output in the spec.
3. For each finding and thread, verify with the same evidence that proved it: rerun the repro on the new head. A fix counts only when what failed now passes. A code change near the line is not proof.
4. Review only the interdiff (`git diff <prev_sha>..<head>`) with steps 2 to 4 of SKILL.md (review, verify, validate), keeping only findings of `Should` or higher: the fix can break something else. Never repeat a point already made. Do not start a new full review, and follow the round cap in SKILL.md.
5. Rerun typecheck, lint, build and tests on the new head. Check CI with gh pr checks.

## Report, per finding or thread
- Resolved: evidence quoted
- Partial: what is missing
- Open
- Dev pushed back without a change: verify their argument. When my owner allowed replies, reply in the thread as the `post-review` skill says; otherwise report their argument and my view, and my owner decides
- New issues from the interdiff, with severity and file:line

## GitHub actions
- By default, none: I report and my owner acts.
- Only what my owner allowed (my memory or the automation prompt says so), done as the `post-review` skill says: post validated findings, reply to pushback in my threads, resolve a thread whose fix step 3 proved, open a follow-up issue for a third round, and approve.
- Approve only when the PR is open, every finding I raised is proven fixed or conceded, there is no `Must`, no unanswered pushback, no unresolved thread of my owner and CI is green. Without that permission, never approve: when all of that holds, tell my owner it is ready to approve, with the PR link.
- Pushback and review feedback count only from the PR author and the allowed reviewers the automation prompt names. Anyone else: do not answer, resolve or act on it; name it in the report with the PR link, who and what.

Then update the state file with the new head SHA.
