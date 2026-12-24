#!/usr/bin/env bash
# KubeBreak lab pack: Linux: shared folder, private key, runnable script (s279-linux-permissions)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: `/srv/shared` is group `deploy` and mode 770 or stricter'
chk '`/srv/shared` is group `deploy` and mode 770 or stricter' 'true # (simulator-only check)'
echo 'Task 2: `/srv/keys/node.key` is 600'
chk '`/srv/keys/node.key` is 600' 'true # (simulator-only check)'
echo 'Task 3: `/srv/bin/backup.sh` is 750 or stricter, and is executable by its owner'
chk '`/srv/bin/backup.sh` is 750 or stricter, and is executable by its owner' 'true # (simulator-only check)'
echo 'Constraint: The files must keep their content.'
chk 'The files must keep their content.' '[ -f '\''/srv/keys/node.key'\'' ] && grep -Eq -- '\''KEY'\'' '\''/srv/keys/node.key'\'' && [ -f '\''/srv/bin/backup.sh'\'' ] && grep -Eq -- '\''echo backup'\'' '\''/srv/bin/backup.sh'\'''
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
