#!/usr/bin/env bash
# KubeBreak lab pack: Incident: the reporting tier will not start (s242-incident-data-tier)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: `report-data` uses the `standard` StorageClass and is Bound'
chk '`report-data` uses the `standard` StorageClass and is Bound' '[ "$(kubectl get pvc/report-data -n reports -o jsonpath='\''{.spec.storageClassName}'\'' 2>/dev/null)" = '\''standard'\'' ] && [ "$(kubectl get pvc/report-data -n reports -o jsonpath='\''{.status.phase}'\'' 2>/dev/null)" = '\''Bound'\'' ]'
echo 'Task 2: Secret `report-db` has a `password` key with the original value'
chk 'Secret `report-db` has a `password` key with the original value' '[ "$(kubectl get secret/report-db -n reports -o jsonpath='\''{.data.password}'\'' 2>/dev/null)" = '\''czNjcjN0LXZhbHVl'\'' ]'
echo 'Task 3: `report` is Ready'
chk '`report` is Ready' '[ "$(kubectl get pods -n reports -l app=report -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
