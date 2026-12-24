#!/usr/bin/env bash
# KubeBreak lab pack: Delete the staging job — not the production one (s90-wrong-context)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Check where you are'
chk 'Check where you are' 'kubectl get deployment/api -n prod-app >/dev/null 2>&1'
echo 'Task 2: Delete batch-import in staging'
chk 'Delete batch-import in staging' '! kubectl get deployment/batch-import -n staging-app >/dev/null 2>&1'
echo 'Task 3: Production untouched'
chk 'Production untouched' '[ "$(kubectl get pods -n prod-app -l app=batch-import -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ] && [ "$(kubectl get pods -n prod-app -l app=api -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
