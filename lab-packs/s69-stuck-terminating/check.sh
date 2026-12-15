#!/usr/bin/env bash
# KubeDrill lab pack: Namespace stuck in Terminating (s69-stuck-terminating)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Find what blocks the namespace'
chk 'Find what blocks the namespace' 'kubectl get namespace/keep >/dev/null 2>&1'
echo 'Task 2: Clear the finalizer on the ConfigMap'
chk 'Clear the finalizer on the ConfigMap' '! kubectl get configmap/stuck -n legacy >/dev/null 2>&1'
echo 'Task 3: Namespace gone, keep untouched'
chk 'Namespace gone, keep untouched' '! kubectl get namespace/legacy >/dev/null 2>&1 && [ "$(kubectl get pods -n keep -l app=safe -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
