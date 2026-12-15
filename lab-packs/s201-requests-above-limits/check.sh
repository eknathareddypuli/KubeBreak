#!/usr/bin/env bash
# KubeDrill lab pack: kubectl apply is refused: requests above limits (s201-requests-above-limits)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Read the validation error'
chk 'Read the validation error' 'kubectl get ns/req-lab >/dev/null 2>&1'
echo 'Task 2: `shop` is created with both requests and limits'
chk '`shop` is created with both requests and limits' 'kubectl get deploy/shop -n req-lab >/dev/null 2>&1 && echo "$(kubectl get deploy/shop -n req-lab -o jsonpath='\''{.spec.template.spec.containers[0].resources.requests.cpu}'\'' 2>/dev/null)" | grep -Eq -- '\''^.+$'\'' && echo "$(kubectl get deploy/shop -n req-lab -o jsonpath='\''{.spec.template.spec.containers[0].resources.limits.memory}'\'' 2>/dev/null)" | grep -Eq -- '\''^.+$'\'''
echo 'Task 3: Both replicas are Ready'
chk 'Both replicas are Ready' '[ "$(kubectl get pods -n req-lab -l app=shop -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
