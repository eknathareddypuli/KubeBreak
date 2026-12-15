#!/usr/bin/env bash
# KubeDrill lab pack: Add a context, then do three jobs in three clusters (s239-add-context-then-work)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Context `prod` exists with namespace `payments`'
chk 'Context `prod` exists with namespace `payments`' 'kubectl config get-contexts -o name | grep -qx '\''prod'\'' && [ "$(kubectl config view -o jsonpath='\''{.contexts[?(@.name=="prod")].context.namespace}'\'')" = '\''payments'\'' ]'
echo 'Task 2: In `prod`, `api` has 3 replicas'
chk 'In `prod`, `api` has 3 replicas' '[ "$(kubectl get deployment/api -n payments -o jsonpath='\''{.spec.replicas}'\'' 2>/dev/null)" = '\''3'\'' ]'
echo 'Task 3: In `staging`, ConfigMap `banner` has `TEXT=freeze`'
chk 'In `staging`, ConfigMap `banner` has `TEXT=freeze`' '[ "$(kubectl get configmap/banner -n staging -o jsonpath='\''{.data.TEXT}'\'' 2>/dev/null)" = '\''freeze'\'' ]'
echo 'Task 4: You end on `dev`'
chk 'You end on `dev`' '[ "$(kubectl config current-context)" = '\''dev'\'' ]'
echo 'Constraint: Nothing else changes: `api` in `dev` and `staging` stays at 1 replica.'
chk 'Nothing else changes: `api` in `dev` and `staging` stays at 1 replica.' '[ "$(kubectl get deployment/api -n dev -o jsonpath='\''{.spec.replicas}'\'' 2>/dev/null)" = '\''1'\'' ] && [ "$(kubectl get deployment/api -n staging -o jsonpath='\''{.spec.replicas}'\'' 2>/dev/null)" = '\''1'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
