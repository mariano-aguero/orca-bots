#!/bin/zsh
# Frees disk space from caches and stale build output.
# Pass "report" to print what it would remove without removing anything.
set -u
export PATH=/opt/homebrew/bin:/usr/local/bin:$HOME/.bun/bin:$HOME/Library/pnpm:$PATH
MODE=${1:-clean}
# Folders whose stale node_modules may go; set DISK_CLEAN_ROOTS to change them.
ROOTS=(${=DISK_CLEAN_ROOTS:-$HOME/Projects})

free_mb() { df -m / | awk 'NR==2 {print $4}' }
has() { command -v $1 >/dev/null || { echo "$1: skipped, not installed"; return 1 } }

# step <label> <command...>: runs the command, prints the space freed and its
# last line of output.
step() {
  local label=$1; shift
  if [[ $MODE == report ]]; then
    echo "$label: would run $*"
    return
  fi
  local before=$(free_mb) out
  if out=$("$@" 2>&1); then
    echo "$label: ok, $(( $(free_mb) - before )) MB. ${out##*$'\n'}"
  else
    echo "$label: failed. ${out##*$'\n'}"
  fi
}

trash_old() { find ~/.Trash -mindepth 1 -maxdepth 1 -ctime +7 -exec rm -rf {} + }
logs_old() { find ~/Library/Logs -type f -mtime +30 -delete }
# bun pm cache rm refuses to run outside a project.
bun_cache() { rm -rf $HOME/.bun/install/cache }

# Keeps only the newest build of each browser.
playwright_old() {
  local dir=~/Library/Caches/ms-playwright b name
  local -a names builds
  for b in $dir/*-<->(N); do names+=(${${b:t}%-*}); done
  for name in ${(u)names}; do
    builds=($dir/$name-<->(nN))
    (( $#builds > 1 )) && rm -rf ${builds[1,-2]}
  done
  return 0
}

recent_file() {
  [[ -n $(find $1 \( -name node_modules -o -name .git \) -prune -o -type f -mtime -30 -print -quit 2>/dev/null) ]]
}

# A node_modules goes when nothing else in its repo changed in 30 days.
node_modules_old() {
  local nm root mb total=0 count=0
  local -A active
  find $ROOTS -name node_modules -type d -prune -print 2>/dev/null | while read -r nm; do
    root=$(git -C ${nm:h} rev-parse --show-toplevel 2>/dev/null) || root=${nm:h}
    [[ -n ${active[$root]-} ]] || active[$root]=$(recent_file $root && echo yes || echo no)
    [[ ${active[$root]} == yes ]] && continue
    mb=$(du -sm $nm | cut -f1)
    (( total += mb, count++ ))
    if [[ $MODE == clean ]]; then
      rm -rf $nm && echo "node_modules: removed $nm ($mb MB)"
    else
      echo "node_modules: would remove $nm ($mb MB)"
    fi
  done
  echo "node_modules total: $count folders, $total MB"
}

echo "mode: $MODE"
echo "free before: $(free_mb) MB"
# docker info hangs when Docker Desktop is stuck; give it 15 seconds.
docker_up() {
  docker info >/dev/null 2>&1 &
  local pid=$! i
  for i in {1..15}; do
    kill -0 $pid 2>/dev/null || { wait $pid; return; }
    sleep 1
  done
  kill $pid 2>/dev/null
  return 1
}

if docker_up; then
  step "docker build cache" docker builder prune -af --filter until=168h
  step "docker images" docker image prune -af --filter until=168h
else
  echo "docker: skipped, not running"
fi
node_modules_old
has pnpm && step "pnpm store" pnpm store prune
has npm && step "npm cache" npm cache clean --force
step "bun cache" bun_cache
has brew && step "homebrew" brew cleanup --prune=30
step "playwright" playwright_old
step "trash" trash_old
step "logs" logs_old
echo "free after: $(free_mb) MB"
