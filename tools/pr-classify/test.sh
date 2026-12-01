#!/usr/bin/env bash
# Runs classify.jq on every fixture in fixtures/cases and checks the state and
# the reason codes. Exit 0 only when every case passes.
set -uo pipefail
dir="$(cd "$(dirname "$0")" && pwd)"
"$dir/fixtures/build.sh"
cfg="$(cat "$dir/fixtures/config.json")"
classifier="${CLASSIFIER:-$dir/classify.jq}"
fail=0
count=0

check() {
  local name="$1" want="$2" patch="${3:-.}" got
  got="$(jq -r --argjson cfg "$(jq "$patch" <<<"$cfg")" -f "$classifier" "$dir/fixtures/cases/$name.json" 2>&1 |
    jq -r '"\(.state) \(.reasons | map(split(":")[0]) | join(","))"' 2>&1)"
  count=$((count + 1))
  if [ "$got" = "$want" ]; then
    echo "ok   $name"
  else
    echo "FAIL $name: want '$want', got '$got'"
    fail=1
  fi
}

check ready                              "ready "
check draft                              "blocked draft"
check conflict                           "blocked conflict"
check mergeability-unknown               "waiting mergeability_unknown"
check ci-failing                         "blocked ci_failing"
check ci-cancelled-not-superseded        "blocked ci_failing"
check ci-running                         "waiting ci_running"
check ci-status-context-failing          "blocked ci_failing"
check open-thread                        "blocked open_threads"
check open-thread-outsider               "ready "
check how-to-test-missing                "blocked how_to_test_missing"
check how-to-test-template               "blocked how_to_test_template"
check how-to-test-commented-out          "blocked how_to_test_template"
check how-to-test-no-output              "blocked how_to_test_no_output"
check how-to-test-head-line              "ready "
check how-to-test-prompt-output          "ready "
check how-to-test-output-in-next-section "blocked how_to_test_no_output"
check approvals-missing                  "waiting approvals"
check approval-on-old-commit             "waiting approvals"
check approval-then-changes-requested    "waiting approvals"
check self-approval-ignored              "waiting approvals"
check blocked-and-waiting                "blocked conflict,approvals"
check incomplete                         "blocked incomplete"
check ci-missing                         "waiting ci_missing"
check ci-action-required                 "waiting ci_running"
check ci-status-context-same-name        "blocked ci_failing"
check open-thread-by-author              "blocked open_threads"
check how-to-test-bare-fence-commands    "blocked how_to_test_no_output"
check how-to-test-empty-fence            "blocked how_to_test_template"
check how-to-test-console-no-output      "blocked how_to_test_no_output"
check how-to-test-fence-attributes       "blocked how_to_test_no_output"
check how-to-test-inline-backticks       "blocked how_to_test_no_output"
check how-to-test-head-in-prose          "blocked how_to_test_no_output"
check how-to-test-tilde-fence            "ready "
check how-to-test-closing-hashes         "ready "
check how-to-test-placeholder-in-output  "ready "
check dismissed-approval                 "waiting approvals"
check bot-approval-ignored               "waiting approvals"
check null-body                          "blocked how_to_test_missing"
check ci-push-run-failing                "blocked ci_failing"
check how-to-test-prompt-comments-only   "blocked how_to_test_no_output"
check how-to-test-config-after-commands  "blocked how_to_test_no_output"
check how-to-test-indented-fence         "ready "
check how-to-test-nested-fence           "ready "
check how-to-test-unterminated           "ready "
extra=2
check open-thread-outsider               "blocked open_threads" '.reviewers = []'
check how-to-test-missing                "ready " '.how_to_test_headings = []'

# The script itself, with a fake gh on PATH. The UNKNOWN retry sleeps 3 s.
script() {
  local name="$1" want="$2" got
  count=$((count + 1))
  got="$(PATH="$dir/fixtures/fakebin:$PATH" FAKE_STATE="$(mktemp -d)" "$dir/pr-classify" --json 2>/dev/null |
    jq -r 'map("\(.number)=\(.state)") | join(" ")' 2>/dev/null)"
  got="${got:-exit $?}"
  if [ "$got" = "$want" ]; then
    echo "ok   script: $name"
  else
    echo "FAIL script: $name: want '$want', got '$got'"
    fail=1
  fi
}

export PR_CLASSIFY_CONFIG="$dir/fixtures/config.json"
export FAKE_SEARCH=$'your-org/your-repo 1\nyour-org/your-repo 2\nyour-org/your-repo 3'
export FAKE_PRS=$'1 conflict\n2 ready\n3 approvals-missing'
script "ready, then waiting, then blocked" "2=ready 3=waiting 1=blocked"
export FAKE_SEARCH='your-org/your-repo 4' FAKE_PRS='4 unknown-then:ready'
script "mergeable read again after UNKNOWN" "4=ready"
export FAKE_SEARCH=$'your-org/your-repo 2\nyour-org/your-repo 5' FAKE_PRS=$'2 ready\n5 fail'
script "a failed fetch fails the run" "exit 1"
scripts=3

cases=$(ls "$dir"/fixtures/cases/*.json | wc -l | tr -d ' ')
if [ "$count" != "$((cases + scripts + extra))" ]; then
  echo "FAIL $cases fixtures and $scripts script checks, but $count checks ran"
  fail=1
fi
[ "$fail" = 0 ] && echo "all $count passed"
exit "$fail"
