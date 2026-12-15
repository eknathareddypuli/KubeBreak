#!/usr/bin/env bash
# KubeDrill lab pack: Debug a crashing pod with a copy, then fix the real cause (s157-debug-copy)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: A debug copy named `billing-debug` was created'
chk 'A debug copy named `billing-debug` was created' '[ -n "$(kubectl get events -n dbgcopy --field-selector involvedObject.name=billing-debug,reason=Scheduled -o name 2>/dev/null)" ]'
echo 'Task 2: Deployment `billing` is fixed and Ready'
chk 'Deployment `billing` is fixed and Ready' '[ "$(kubectl get pods -n dbgcopy -l app=billing -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ] && echo "$(kubectl get deployment/billing -n dbgcopy -o jsonpath='\''{.spec.template.spec.containers[0].command[*]}'\'' 2>/dev/null)" | grep -Eq -- '\''^((?!exit 3).)*$'\'''
echo 'Task 3: The debug pod is cleaned up'
chk 'The debug pod is cleaned up' '! kubectl get pod/billing-debug -n dbgcopy >/dev/null 2>&1'
echo 'Constraint: Keep the Deployment (do not delete and recreate it) and keep image `nginx:1.25`.'
chk 'Keep the Deployment (do not delete and recreate it) and keep image `nginx:1.25`.' '[ "$(kubectl get deployment/billing -n dbgcopy -o jsonpath='\''{.metadata.annotations.kubedrill/original}'\'' 2>/dev/null)" = '\''yes'\'' ] && [ "$(kubectl get deployment/billing -n dbgcopy -o jsonpath='\''{.spec.template.spec.containers[0].image}'\'' 2>/dev/null)" = '\''nginx:1.25'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
