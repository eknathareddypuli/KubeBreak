#!/usr/bin/env bash
# KubeBreak lab pack: Symptom set: three pods Pending, three different causes (s229-pending-three-causes)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: `ledger` is Ready'
chk '`ledger` is Ready' '[ "$(kubectl get pods -n triage-p -l app=ledger -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo 'Task 2: `mailer` is Ready'
chk '`mailer` is Ready' '[ "$(kubectl get pods -n triage-p -l app=mailer -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo 'Task 3: `render` is Ready and still uses `render-data`'
chk '`render` is Ready and still uses `render-data`' '[ "$(kubectl get pods -n triage-p -l app=render -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ] && kubectl get pvc/render-data -n triage-p >/dev/null 2>&1'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
