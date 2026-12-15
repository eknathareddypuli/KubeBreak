#!/usr/bin/env bash
# KubeDrill lab pack: Pods will not create: dead admission webhook (s72-dead-webhook)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Find why pods are rejected'
chk 'Find why pods are rejected' 'kubectl get validatingwebhookconfiguration/policy-guard >/dev/null 2>&1'
echo 'Task 2: Restore the webhook backend'
chk 'Restore the webhook backend' '[ "$(kubectl get pods -n policy -l app=policy-hook -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo 'Task 3: web pods Ready, policy still enforced'
chk 'web pods Ready, policy still enforced' '[ "$(kubectl get pods -n shop -l app=web -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ] && kubectl get validatingwebhookconfiguration/policy-guard >/dev/null 2>&1'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
