#!/bin/sh
# Says yes or no to starting a review worker. One review checkout at a time:
# any workspace of this bot outside its home counts, running or paused, until
# it is removed after the review is posted. A state/hold file blocks every
# start, and so does a 1 minute load average at or over the limit below. A
# shared gate for the workers of all your bots, when set, has the last word.
# Prints "yes", or "no <reason>" and exits 1.
set -eu
home="$(cd "$(dirname "$0")/../.." && pwd)"
bot=${BOT_NAME:-Pull request reviewer}
max_load=${REVIEW_MAX_LOAD:-}  # empty: 4 per CPU
slot_gate=${SLOT_GATE:-}       # optional: a script that prints yes or no
if [ -e "$home/state/hold" ]; then
  echo "no hold: $(head -1 "$home/state/hold")"; exit 1
fi
if [ -r /proc/loadavg ]; then
  cpus=$(getconf _NPROCESSORS_ONLN)
  load=$(cut -d' ' -f1 /proc/loadavg)
else
  cpus=$(/usr/sbin/sysctl -n hw.ncpu)
  load=$(/usr/sbin/sysctl -n vm.loadavg | awk '{print $2}')
fi
max_load=${max_load:-$((cpus * 4))}
if ! awk -v l="$load" -v m="$max_load" 'BEGIN { exit !(l < m) }'; then
  echo "no load: 1 minute load $load, needs under $max_load"; exit 1
fi
"${ORCA_CLI_COMMAND:-orca}" worktree ps --since 90d --json | BOT_NAME="$bot" python3 -I -c '
import json, os, sys
r = json.load(sys.stdin)["result"]
busy = [w["path"].rsplit("/", 1)[-1] for w in r["worktrees"]
        if w.get("bot") == os.environ["BOT_NAME"] and not w.get("botHome")]
if busy:
    print("no checkout open: " + ", ".join(busy) + " (post it, then remove it with orca worktree rm)")
    sys.exit(1)
'
if [ -n "$slot_gate" ]; then
  SLOT_BOT="$bot" exec "$slot_gate"
fi
echo yes
