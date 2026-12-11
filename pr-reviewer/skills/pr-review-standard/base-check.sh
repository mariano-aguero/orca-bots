#!/bin/sh
# Prints a pull request's base branch and every base change since a time, so a
# re-review also covers the commits a retarget brought in with no new push.
# Usage: base-check.sh <owner/repo> <number> <since, ISO time in UTC>
# Exit 0: base unchanged since then. Exit 3: base moved. Other: gh failed.
set -eu
repo=$1 n=$2 since=$3
out=$(gh api graphql -F o="${repo%/*}" -F r="${repo#*/}" -F n="$n" -f query='
query($o:String!,$r:String!,$n:Int!){repository(owner:$o,name:$r){pullRequest(number:$n){
  baseRefName
  timelineItems(itemTypes:[BASE_REF_CHANGED_EVENT],last:50){nodes{
    ... on BaseRefChangedEvent{createdAt previousRefName currentRefName}}}}}}' \
  --jq '.data.repository.pullRequest | .baseRefName, (.timelineItems.nodes[] | [.createdAt, .previousRefName, .currentRefName] | @tsv)')
printf '%s\n' "$out" | awk -F '\t' -v since="$since" '
  NR == 1 { print "base now: " $0; next }
  $1 > since { print "base changed at " $1 " from " $2 " to " $3; moved = 1 }
  END { exit moved ? 3 : 0 }'
