#!/usr/bin/env bash
# KubeDrill lab pack: Two containers in one pod: which one is crashing? (s182-multi-logs)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Save the previous run of the crashing container to `/root/sync-crash.log`'
chk 'Save the previous run of the crashing container to `/root/sync-crash.log`' '[ -f '\''/root/sync-crash.log'\'' ] && grep -Eq -- '\''6397'\'' '\''/root/sync-crash.log'\'''
echo 'Task 2: Fix the port typo in the Deployment so both containers stay up'
chk 'Fix the port typo in the Deployment so both containers stay up' '[ "$(kubectl get pods -n logs-lab -l app=checkout -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
