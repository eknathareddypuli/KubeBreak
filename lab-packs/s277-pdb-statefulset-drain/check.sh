#!/usr/bin/env bash
# KubeBreak lab pack: Drain hangs on a StatefulSet: the budget allows zero disruptions (s277-pdb-statefulset-drain)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: The budget allows one disruption (`minAvailable: 2`) and still exists'
chk 'The budget allows one disruption (`minAvailable: 2`) and still exists' '[ "$(kubectl get pdb/store-pdb -n data -o jsonpath='\''{.spec.minAvailable}'\'' 2>/dev/null)" = '\''2'\'' ]'
echo 'Task 2: `worker1` is drained and no `store` pod runs on it'
chk '`worker1` is drained and no `store` pod runs on it' '[ "$(kubectl get node worker1 -o jsonpath='\''{.spec.unschedulable}'\'' 2>/dev/null)" = "true" ] && [ "$(kubectl get pods -n data --field-selector spec.nodeName=worker1 --no-headers 2>/dev/null | wc -l)" -eq 0 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
