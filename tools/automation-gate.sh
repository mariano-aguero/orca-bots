#!/bin/sh
# Precheck for scheduled Orca automations: skip the run when the machine is
# overloaded, or when this automation already started within the last GAP
# minutes. Chain it before gh-changed.sh with &&.
# Usage: automation-gate.sh <name> [max_load] [gap_minutes=20]
# max_load is the 1 minute load average; it defaults to 4 per CPU.
set -eu
name=${1:?usage: automation-gate.sh <name> [max_load] [gap_minutes]}
if [ -r /proc/loadavg ]; then
  cpus=$(/usr/bin/getconf _NPROCESSORS_ONLN)
  load=$(cut -d' ' -f1 /proc/loadavg)
else
  cpus=$(/usr/sbin/sysctl -n hw.ncpu)
  load=$(/usr/sbin/sysctl -n vm.loadavg | awk '{print $2}')
fi
max_load=${2:-$((cpus * 4))}
gap=${3:-20}
awk -v l="$load" -v m="$max_load" 'BEGIN { exit !(l <= m) }' || exit 1
dir=${XDG_STATE_HOME:-$HOME/.local/state}/orca-bots/automation-stamps
mkdir -p "$dir"
stamp=$dir/$name
[ -n "$(find "$stamp" -mmin -"$gap" 2>/dev/null)" ] && exit 1
touch "$stamp"
