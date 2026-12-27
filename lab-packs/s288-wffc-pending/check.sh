#!/usr/bin/env bash
# KubeBreak lab pack: Storage: a claim that is Pending and not broken (s288-wffc-pending)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: The claim is Bound'
chk 'The claim is Bound' '[ "$(kubectl get pvc/reports -n data -o jsonpath='\''{.status.phase}'\'' 2>/dev/null)" = '\''Bound'\'' ]'
echo 'Task 2: `reporter` is Running with the claim mounted at `/data`'
chk '`reporter` is Running with the claim mounted at `/data`' '[ "$(kubectl get pods -n data -l app=reporter -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ] && echo "$(kubectl get pod/reporter -n data -o jsonpath='\''{.spec.containers[0].volumeMounts[0].mountPath}'\'' 2>/dev/null)" | grep -Eq -- '\''^/data$'\'''
echo 'Constraint: Keep the claim `reports` (do not delete it).'
chk 'Keep the claim `reports` (do not delete it).' '[ "$(kubectl get pvc/reports -n data -o jsonpath='\''{.spec.storageClassName}'\'' 2>/dev/null)" = '\''local'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
