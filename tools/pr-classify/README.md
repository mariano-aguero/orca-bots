# pr-classify

Lists every open PR that `author` opened in the `org` of `config.json` and says whether each one is ready to merge, blocked or waiting, with the reasons. It only reads from GitHub. Bots use it as their one definition of ready, so none of them computes approvals, checks, threads and conflicts by hand, and none reports a PR ready while a check is red.

## Run

```bash
./pr-classify          # text table
./pr-classify --json   # one object per PR: repo, number, url, title, state, reasons[]
```

Needs `gh` (logged in with read access to the org) and `jq` 1.6 or later. Copy the folder somewhere stable. A symlink to the script does not find `config.json`, so put a small wrapper on your PATH, which the bots call as `pr-classify`:

```sh
mkdir -p "$HOME/.local/share/orca-bots" && cp -R tools/pr-classify "$HOME/.local/share/orca-bots/"
printf '#!/bin/sh\nexec "%s" "$@"\n' "$HOME/.local/share/orca-bots/pr-classify/pr-classify" > "$HOME/.local/bin/pr-classify"
chmod +x "$HOME/.local/bin/pr-classify"
```
 `PR_CLASSIFY_CONFIG=<file>` points it at another config.

## Config

| Key | Meaning |
| --- | --- |
| `org` | GitHub owner whose PRs it searches |
| `author` | whose PRs, `@me` by default |
| `approvals_required` | approvals on the head commit a PR needs |
| `reviewers` | logins whose unresolved threads block; empty means any person, bots left out |
| `how_to_test_headings` | headings of the section that must hold real output; empty turns the check off |
| `template_placeholders` | strings that mean the PR template was never filled, such as `<project>` |
| `output_line_patterns` | regexes for a line that counts as output on its own, such as `^\\s*head:\\s*[0-9a-f]{7,40}\\s*$` |
| `shell_languages`, `output_languages` | fence languages read as commands and as their output |

## Test

```bash
./test.sh
```

`test.sh` first writes the cases in `fixtures/cases/` from `fixtures/base.json`, a synthetic `pr.graphql` response, through `fixtures/build.sh`, and runs them with `fixtures/config.json`. `CLASSIFIER=<file> ./test.sh` runs the cases against another classifier, which is how a stub was checked to fail them. The last checks run `pr-classify` itself with `fixtures/fakebin/gh` on `PATH`: the order of the table, the second read after `UNKNOWN`, and a failed fetch failing the run.

## Rules

A PR is ready when none of the reasons below apply. It is blocked when any reason is one the author fixes, and waiting when the only reasons are reviewers or time.

| Reason | State | When |
| --- | --- | --- |
| `draft` | blocked | the PR is a draft |
| `conflict` | blocked | `mergeable` is `CONFLICTING` |
| `ci_failing` | blocked | the latest run of some check failed, was cancelled or timed out |
| `open_threads` | blocked | an unresolved review thread whose first comment is from someone in `reviewers` |
| `how_to_test_missing` | blocked | no section with a heading in `how_to_test_headings` |
| `how_to_test_template` | blocked | the section is empty once HTML comments are removed, or still has one of `template_placeholders` |
| `how_to_test_no_output` | blocked | the section has commands but no output |
| `incomplete` | blocked | reviews, threads or checks run past one page, so the PR has to be read by hand |
| `approvals` | waiting | fewer than `approvals_required` people approved the head commit |
| `ci_running` | waiting | the latest run of some check has not finished, or waits for someone to approve it (`ACTION_REQUIRED`) |
| `ci_missing` | waiting | the head commit has no checks yet |
| `mergeability_unknown` | waiting | GitHub had not computed `mergeable` after a second read |

Details:

- Checks are grouped by workflow and check name, and the run with the highest `databaseId` decides. A cancelled run followed by a passing one is green. GitHub's own `statusCheckRollup.state` is not used, because it reports the cancelled run as a failure. `SKIPPED` and `NEUTRAL` count as green. A head with no checks is waiting, since right after a push CI has not reported yet; in a repository with no CI at all, no PR is ever ready. Two check runs from different apps with the same name and no workflow are read as one check, because the query cannot tell them from a rerun.
- An approval counts when it is that person's latest `APPROVED`, `CHANGES_REQUESTED` or `DISMISSED` review and it was left on the head commit. The PR author, bots and deleted accounts do not count.
- An unresolved thread counts when its first comment is from anyone in `reviewers`, the PR author included, since the list names them. With an empty list, any person counts and bots do not.
- The How to test section ends at the next heading of the same or a higher level. Output means one of:
  - a shell block (a language in `shell_languages`) with a `$ ` prompt line and a line the command printed, which is any line that is not a prompt, a `#` comment, blank, or the continuation of a line ending in a backslash;
  - a non-empty block in one of `output_languages` (a bare fence is `""`) right after a shell block;
  - a line that matches one of `output_line_patterns`.

  Prose that describes the result does not count. Fences may be indented and may use more than three backticks or tildes; one left open at the end of the body still counts. HTML comments are removed from the whole body first, so an unclosed `<!--` inside a code block hides what follows it.
