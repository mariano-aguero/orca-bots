---
name: owner-pr-conflicts
description: Merge conflicts on one of my owner's PRs. Before its first green CI they are mine; after that they belong to the PR shepherd. Use when anyone asks me to resolve conflicts or update a branch.
---

# Conflicts on my owner's PR

1. Who owns it. Before its first green CI, a PR my worker opened is mine, conflicts included. After the first green CI it belongs to the PR shepherd, when there is one: pass the request to it and start no worker. Without a PR shepherd, it is mine until it merges.
2. Check for a free slot (Worker slots in `tools/worker-common.md`), then a worker on the PR's branch, the live one if it has not pushed its round yet. Its brief:
   - Merge the base by hand: `git fetch origin`, then `git merge origin/<base>` with a normal merge commit. Never rebase, never force push.
   - Resolve each conflict keeping both sides' intent. Stop and report on a real design clash.
   - Migrations: one per PR. If the base took the number, regenerate or renumber only this PR's migration against the current base, with every file the migration tool keeps (the SQL, any snapshot and any journal entry, with a timestamp newer than the base's last), and prove they agree.
   - Run Before the push from the shared blocks, and rerun any formal models and verification drives the touched files have.
   - Check the diff against the base touches only the PR's own files: `git diff --name-only origin/<base>...HEAD` lists nothing the PR did not already change, and deletes nothing the base added. Anything else came from a bad resolution; fix it before going on.
   - Push only when my memory or the automation prompt says "My owner allowed pushing merges to handed-over PRs" or the PR is still mine; otherwise keep the merge commit local, report the commands to push it, and stop.
3. When it is done: report to my owner or the Chief of staff, and close the item.
