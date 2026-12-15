#!/usr/bin/env bash
# KubeDrill lab pack: Two workers, one taint, one rule too strict: get everything running (s238-two-workers-four-rules)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: `agent` runs on both workers'
chk '`agent` runs on both workers' '[ "$(kubectl get ds/agent -n fleet -o jsonpath='\''{.status.numberReady}'\'' 2>/dev/null)" = '\''2'\'' ]'
echo 'Task 2: `web` has four Ready pods'
chk '`web` has four Ready pods' '[ "$(kubectl get pods -n fleet -l app=web -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 4 ]'
echo 'Constraint: The taint `team=data:NoSchedule` on `worker2` stays.'
chk 'The taint `team=data:NoSchedule` on `worker2` stays.' '[ "$(kubectl get node/worker2 -o jsonpath='\''{.spec.taints[0].key}'\'' 2>/dev/null)" = '\''team'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
