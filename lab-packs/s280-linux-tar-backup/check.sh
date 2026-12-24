#!/usr/bin/env bash
# KubeBreak lab pack: Linux: back up a folder with tar and restore one file (s280-linux-tar-backup)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: `/backup/app.tgz` exists'
chk '`/backup/app.tgz` exists' '[ -f '\''/backup/app.tgz'\'' ]'
echo 'Task 2: The archive is restored under `/restore`'
chk 'The archive is restored under `/restore`' '[ -f '\''/restore/srv/app/conf/app.conf'\'' ] && grep -Eq -- '\''mode=prod'\'' '\''/restore/srv/app/conf/app.conf'\'' && [ -f '\''/restore/srv/app/data/orders.db'\'' ] && grep -Eq -- '\''rows'\'' '\''/restore/srv/app/data/orders.db'\'''
echo 'Constraint: Do not delete anything under /srv/app.'
chk 'Do not delete anything under /srv/app.' '[ -f '\''/srv/app/conf/app.conf'\'' ] && grep -Eq -- '\''mode=prod'\'' '\''/srv/app/conf/app.conf'\'''
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
