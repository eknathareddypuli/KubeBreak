#!/usr/bin/env bash
# KubeDrill lab pack: Deployment has no pods: its ServiceAccount does not exist (s218-missing-sa-view)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Find the error and the account name'
chk 'Find the error and the account name' 'kubectl get deploy/reporter -n metrics >/dev/null 2>&1'
echo 'Task 2: ServiceAccount `metrics-reader` exists'
chk 'ServiceAccount `metrics-reader` exists' 'kubectl get sa/metrics-reader -n metrics >/dev/null 2>&1'
echo 'Task 3: It may read pods in `metrics`, but not delete them or read pods elsewhere'
chk 'It may read pods in `metrics`, but not delete them or read pods elsewhere' '[ "$(kubectl auth can-i list pods --as=system:serviceaccount:metrics:metrics-reader -n metrics 2>/dev/null)" = yes ] && [ "$(kubectl auth can-i delete pods --as=system:serviceaccount:metrics:metrics-reader -n metrics 2>/dev/null)" = no ] && [ "$(kubectl auth can-i list pods --as=system:serviceaccount:metrics:metrics-reader -n default 2>/dev/null)" = no ]'
echo 'Task 4: Both pods are running'
chk 'Both pods are running' '[ "$(kubectl get pods -n metrics -l app=reporter -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
