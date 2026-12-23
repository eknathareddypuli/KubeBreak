#!/usr/bin/env bash
# KubeBreak lab pack: Set up kubeconfig contexts for two environments (s89-context-namespace)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Context `staging` → namespace staging-app'
chk 'Context `staging` → namespace staging-app' 'kubectl config get-contexts -o name | grep -qx '\''staging'\'' && [ "$(kubectl config view -o jsonpath='\''{.contexts[?(@.name=="staging")].context.namespace}'\'')" = '\''staging-app'\'' ]'
echo 'Task 2: Context `prod` → namespace prod-app'
chk 'Context `prod` → namespace prod-app' 'kubectl config get-contexts -o name | grep -qx '\''prod'\'' && [ "$(kubectl config view -o jsonpath='\''{.contexts[?(@.name=="prod")].context.namespace}'\'')" = '\''prod-app'\'' ]'
echo 'Task 3: Scale staging api to 3 (no -n), prod untouched'
chk 'Scale staging api to 3 (no -n), prod untouched' '[ "$(kubectl config current-context)" = '\''staging'\'' ] && [ "$(kubectl get deployment/api -n staging-app -o jsonpath='\''{.spec.replicas}'\'' 2>/dev/null)" = '\''3'\'' ] && [ "$(kubectl get deployment/api -n prod-app -o jsonpath='\''{.spec.replicas}'\'' 2>/dev/null)" = '\''2'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
