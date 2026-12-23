#!/usr/bin/env bash
# KubeBreak lab pack: PriorityClass: a missing class and a batch job that evicts (s133-priorityclass-policy)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Create PriorityClass `business-critical` (value 1000000)'
chk 'Create PriorityClass `business-critical` (value 1000000)' '[ "$(kubectl get priorityclass/business-critical -o jsonpath='\''{.value}'\'' 2>/dev/null)" = '\''1000000'\'' ]'
echo 'Task 2: `checkout` runs 2 Ready pods and the fillers are only partly displaced'
chk '`checkout` runs 2 Ready pods and the fillers are only partly displaced' '[ "$(kubectl get pods -n shop-p -l app=checkout -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ] && [ "$(kubectl get pods -n shop-p -l app=filler -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 3 ]'
echo 'Task 3: `report-prio` keeps value 50000 but never preempts (`preemptionPolicy: Never`)'
chk '`report-prio` keeps value 50000 but never preempts (`preemptionPolicy: Never`)' '[ "$(kubectl get priorityclass/report-prio -o jsonpath='\''{.preemptionPolicy}'\'' 2>/dev/null)" = '\''Never'\'' ] && [ "$(kubectl get priorityclass/report-prio -o jsonpath='\''{.value}'\'' 2>/dev/null)" = '\''50000'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
