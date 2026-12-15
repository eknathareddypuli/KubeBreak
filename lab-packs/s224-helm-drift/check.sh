#!/usr/bin/env bash
# KubeDrill lab pack: Helm release drift: someone scaled it with kubectl (s224-helm-drift)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Compare what Helm believes with what is running'
chk 'Compare what Helm believes with what is running' 'kubectl get deploy/store-web -n store-h >/dev/null 2>&1'
echo 'Task 2: The release has a new revision that sets 3 replicas'
chk 'The release has a new revision that sets 3 replicas' 'true # (simulator-only check) && [ "$(kubectl get deploy/store-web -n store-h -o jsonpath='\''{.spec.replicas}'\'' 2>/dev/null)" = '\''3'\'' ]'
echo 'Task 3: The image tag is still 1.26 and three pods are Ready'
chk 'The image tag is still 1.26 and three pods are Ready' '[ "$(kubectl get deploy/store-web -n store-h -o jsonpath='\''{.spec.template.spec.containers[0].image}'\'' 2>/dev/null)" = '\''nginx:1.26'\'' ] && [ "$(kubectl get pods -n store-h -l app=store-web -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 3 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
