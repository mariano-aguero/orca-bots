#!/bin/sh
# Lists the owner's recent pull requests in every repo of the owners below with
# their head, update time and check results. gh-changed runs it and starts the
# bot only when it changes. While a QUEUED line waits in state/worker-queue.txt
# and a worker slot is free, it prints the time so the round always runs. The
# slot comes from SLOT_GATE (the path to tools/slot-gate) when set, otherwise
# from max_workers below. Prechecks get a short PATH, so set ORCA to the orca
# binary when it is not on it.
owners="your-org"
max_workers=4
bot="PR shepherd"
orca=${ORCA:-orca}
since=$(date -u -v-14d +%Y-%m-%d 2>/dev/null || date -u -d '14 days ago' +%Y-%m-%d)
for owner in $owners; do
  gh search prs --owner "$owner" --author @me --updated ">=$since" --limit 200 \
    --json repository --jq '.[].repository.nameWithOwner'
done | sort -u | while read -r repo; do
  gh pr list -R "$repo" --author @me --state all --limit 30 \
    --json number,state,updatedAt,headRefOid,statusCheckRollup \
    --jq '.[] | [.number, .state, .updatedAt, .headRefOid, ([.statusCheckRollup[]? | .conclusion // .state] | join(","))] | @tsv' |
    sed "s|^|$repo	|"
done
queue="$(dirname "$0")/worker-queue.txt"
if grep -q '^QUEUED |' "$queue" 2>/dev/null; then
  if [ -n "${SLOT_GATE:-}" ]; then
    ORCA_CLI_COMMAND=$orca SLOT_BOT="$bot" "$SLOT_GATE" >/dev/null && date -u +queue-refill-%s
  elif command -v "$orca" >/dev/null; then
    live=$("$orca" bot work list --bot "$bot" | grep -c 'working')
    [ "$live" -lt "$max_workers" ] && date -u +queue-refill-%s
  fi
fi
exit 0
