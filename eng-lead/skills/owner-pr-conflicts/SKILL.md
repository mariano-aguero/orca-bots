---
name: owner-pr-conflicts
description: Resolve merge conflicts on one of my owner's open PRs, only when the PR shepherd hands that PR to me. Use when the PR shepherd asks to resolve conflicts or update the branch on a PR of my owner's.
---

# Conflicts on my owner's PR

0. A PR of my owner's that one of my live workers opened is mine: that worker resolves its conflicts. Any other PR of my owner's belongs to the PR shepherd, and I touch it only when it hands it to me; otherwise I pass the request to it.
1. Add an item. Confirm with bot:PR shepherd that it handed me the PR and will not push to the branch while I have it.
2. Check for a free slot (skill worker-brief, Slots), then start a worker on the PR's branch with `--base-branch <head branch>`. Its brief:
   - Merge the base by hand: `git fetch origin`, then `git merge origin/<base>` with a normal merge commit. Never rebase, never force push.
   - Resolve each conflict keeping both sides' intent. Stop and report on a real design clash.
   - Migrations: one per PR. If the base took the number, regenerate or renumber only this PR's migration against the current base, with every file the migration tool keeps (the SQL, any snapshot and any journal entry, with a timestamp newer than the base's last), and prove they agree. Point out other open PRs that use the same number.
   - Run typecheck, lint and the affected tests (skill worker-brief, Local checks are scoped), and rerun any formal models and verification drives the touched files have.
   - Check the diff against the base touches only the PR's own files: `git diff --name-only origin/<base>...HEAD` lists nothing the PR did not already change. Anything else came from a bad resolution; fix it before going on.
   - Push only when my memory or the automation prompt says "My owner allowed pushing merges to handed-over PRs": plain `git push`, then watch CI in the foreground. Without that line, keep the merge commit local in the worktree, report the commands to push it, and stop.
   - Once CI is green, request reviewers only as worker-brief's PR rules allow. Change the PR body only if the migration number changed.
3. When it is done: tell the PR shepherd the branch is free, report to my owner or the Chief of staff, and close the item.
