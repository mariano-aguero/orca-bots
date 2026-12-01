#!/usr/bin/env bash
# Writes fixtures/cases/*.json from fixtures/base.json, a synthetic pr.graphql
# response. Each case changes only what it tests. test.sh runs it first.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p cases
rm -f cases/*.json

ready_body='## What

Adds a thing.

## How to test

```bash
# build first
bun install
bunx nx test my-package
```

```
Test Files  12 passed (12)
     Tests  140 passed (140)
```

## Checklist

- [x] done'

# The ready PR: two reviewers approved the head, the cancelled "PR evidence"
# run was superseded by a passing one (as in a real response), and the only
# reviewer thread is resolved.
ready="$(jq --arg body "$ready_body" '
  .pullRequest.author = {login: "you", __typename: "User"}
  | .pullRequest.mergeable = "MERGEABLE"
  | .pullRequest.body = $body
  | .pullRequest.headRefOid as $h
  | .pullRequest.reviews.nodes += [{author: {login: "bob", __typename: "User"},
      state: "APPROVED", submittedAt: "2025-01-10T11:20:00Z", commit: {oid: $h}}]
  | .pullRequest.reviewThreads.nodes = [{isResolved: true,
      comments: {nodes: [{author: {login: "bob", __typename: "User"}}]}}]
' base.json)"

case_() { jq "$2" <<<"$ready" > "cases/$1.json"; }

case_ ready '.'
case_ draft '.pullRequest.isDraft = true'
case_ conflict '.pullRequest.mergeable = "CONFLICTING"'
case_ mergeability-unknown '.pullRequest.mergeable = "UNKNOWN"'
case_ ci-failing '(.pullRequest.commits.nodes[0].commit.statusCheckRollup.contexts.nodes[] | select(.name == "ci")).conclusion = "FAILURE"'
case_ ci-cancelled-not-superseded '.pullRequest.commits.nodes[0].commit.statusCheckRollup.contexts.nodes |= map(select(.name != "PR evidence" or .conclusion == "CANCELLED"))'
case_ ci-running '(.pullRequest.commits.nodes[0].commit.statusCheckRollup.contexts.nodes[] | select(.name == "ci")) |= (.status = "IN_PROGRESS" | .conclusion = null)'
case_ ci-status-context-failing '.pullRequest.commits.nodes[0].commit.statusCheckRollup.contexts.nodes += [{__typename: "StatusContext", context: "vercel", state: "FAILURE"}]'
case_ open-thread '.pullRequest.reviewThreads.nodes += [{isResolved: false, comments: {nodes: [{author: {login: "alice", __typename: "User"}}]}}]'
case_ open-thread-outsider '.pullRequest.reviewThreads.nodes += [{isResolved: false, comments: {nodes: [{author: {login: "someone-else", __typename: "User"}}]}}]'
case_ how-to-test-missing '.pullRequest.body = "## What\n\nAdds a thing.\n\n## Checklist\n"'
case_ how-to-test-template '.pullRequest.body = "## What\n\n## How to test\n\n<!-- Replace <project> with the package you touched. -->\n\n```bash\nbun install\nbunx nx run-many -t typecheck lint test build --projects=<project>\n```\n\n<!-- Say what a reviewer should see. -->\n\n## Checklist\n"'
case_ how-to-test-commented-out '.pullRequest.body = "## How to test\n\n<!-- paste output here -->\n\n## Checklist\n"'
case_ how-to-test-no-output '.pullRequest.body = "## How to test\r\n\r\n```bash\r\nbun install\r\nbunx nx test my-package\r\n```\r\n\r\nThe tests pass.\r\n"'
case_ how-to-test-head-line '.pullRequest.body = "### How to Test:\n\n```bash\nRUN=$(tools/verify/up.sh | tail -1)\n```\n\nhead: 37f3c6e0f3cd3b78d76478b2a2f5864d25c3939f\n"'
case_ how-to-test-prompt-output '.pullRequest.body = "## How to verify\n\n```console\n$ pnpm test\n888 passed\n```\n"'
case_ how-to-test-output-in-next-section '.pullRequest.body = "## How to test\n\n```bash\nbun test\n```\n\n## Notes\n\n```\n12 passed\n```\n"'
case_ approvals-missing '.pullRequest.reviews.nodes |= map(select(.author.login? != "bob"))'
case_ approval-on-old-commit '(.pullRequest.reviews.nodes[] | select(.author.login? == "bob")).commit.oid = "0000000000000000000000000000000000000000"'
case_ approval-then-changes-requested '.pullRequest.headRefOid as $h | .pullRequest.reviews.nodes += [{author: {login: "bob", __typename: "User"}, state: "CHANGES_REQUESTED", submittedAt: "2025-01-10T11:30:00Z", commit: {oid: $h}}]'
case_ self-approval-ignored '.pullRequest.headRefOid as $h | .pullRequest.reviews.nodes |= map(select(.author.login? != "bob")) | .pullRequest.reviews.nodes += [{author: {login: "you", __typename: "User"}, state: "APPROVED", submittedAt: "2025-01-10T11:30:00Z", commit: {oid: $h}}]'
case_ blocked-and-waiting '.pullRequest.mergeable = "CONFLICTING" | .pullRequest.reviews.nodes |= map(select(.author.login? != "bob"))'
case_ incomplete '.pullRequest.reviewThreads.pageInfo.hasNextPage = true'
case_ ci-missing '.pullRequest.commits.nodes[0].commit.statusCheckRollup = null'
case_ ci-action-required '(.pullRequest.commits.nodes[0].commit.statusCheckRollup.contexts.nodes[] | select(.name == "ci")).conclusion = "ACTION_REQUIRED"'
case_ ci-status-context-same-name '.pullRequest.commits.nodes[0].commit.statusCheckRollup.contexts.nodes += [{__typename: "StatusContext", context: "CI / ci", state: "FAILURE"}]'
case_ open-thread-by-author '.pullRequest.reviewThreads.nodes += [{isResolved: false, comments: {nodes: [{author: {login: "you", __typename: "User"}}]}}]'
case_ how-to-test-bare-fence-commands '.pullRequest.body = "## How to test\n\n```\nbun install\nbun test\n```\n"'
case_ how-to-test-empty-fence '.pullRequest.body = "## How to test\n\n```\n```\n"'
case_ how-to-test-console-no-output '.pullRequest.body = "## How to test\n\n```console\n$ bun test\n\n$ bun lint\n```\n"'
case_ how-to-test-fence-attributes '.pullRequest.body = "## How to test\n\n```bash title=\"run\"\nbun test\n```\n"'
case_ how-to-test-inline-backticks '.pullRequest.body = "## How to test\n\n```bun test``` then check.\n\n## Notes\n\n```bash\nx\n```\n```\n12 passed\n```\n"'
case_ how-to-test-head-in-prose '.pullRequest.body = "## How to test\n\n```bash\nbun test\n```\n\nhead: deadbeef was not built yet\n"'
case_ how-to-test-tilde-fence '.pullRequest.body = "## How to test\n\n~~~bash\n# build first\nbun test\n~~~\n\n```\n12 passed\n```\n"'
case_ how-to-test-closing-hashes '.pullRequest.body = "## How to test ##\n\n```bash\nbun test\n```\n```\n12 passed\n```\n"'
case_ how-to-test-placeholder-in-output '.pullRequest.body = "## How to test\n\n```bash\nnx test <project>\n```\n```\nerror: unknown project <project>\n```\n"'
case_ dismissed-approval '(.pullRequest.reviews.nodes) += [{author: {login: "bob", __typename: "User"}, state: "DISMISSED", submittedAt: "2025-01-10T11:40:00Z", commit: {oid: "0000000000000000000000000000000000000000"}}]'
case_ bot-approval-ignored '.pullRequest.headRefOid as $h | .pullRequest.reviews.nodes |= map(select(.author.login? != "bob")) | .pullRequest.reviews.nodes += [{author: {login: "copilot", __typename: "Bot"}, state: "APPROVED", submittedAt: "2025-01-10T11:30:00Z", commit: {oid: $h}}]'
case_ null-body '.pullRequest.body = null'
case_ ci-push-run-failing '.pullRequest.commits.nodes[0].commit.statusCheckRollup.contexts.nodes += [(.pullRequest.commits.nodes[0].commit.statusCheckRollup.contexts.nodes[] | select(.name == "ci") | .conclusion = "FAILURE" | .databaseId -= 1 | .checkSuite.workflowRun.event = "push")]'
case_ how-to-test-prompt-comments-only '.pullRequest.body = "## How to test\n\n```console\n$ bun install \\\n  --frozen-lockfile\n# then build\n$ bun run build\n```\n"'
case_ how-to-test-config-after-commands '.pullRequest.body = "## How to test\n\n```bash\nbun test\n```\n\n```json\n{\"a\": 1}\n```\n"'
case_ how-to-test-indented-fence '.pullRequest.body = "## How to test\n\n1. Run:\n\n    ```bash\n    bun test\n    ```\n    ```\n    12 passed\n    ```\n"'
case_ how-to-test-nested-fence '.pullRequest.body = "## How to test\n\n````bash\nbun test\n```\nnot a close\n````\n\n```\n12 passed\n```\n"'
case_ how-to-test-unterminated '.pullRequest.body = "## How to test\n\n```console\n$ bun test\n12 passed"'
