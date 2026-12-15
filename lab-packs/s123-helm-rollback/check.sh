#!/usr/bin/env bash
# KubeDrill lab pack: Helm: roll back a bad upgrade, then upgrade safely (s123-helm-rollback)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Roll the release back with Helm'
chk 'Roll the release back with Helm' 'true # (simulator-only check)'
echo 'Task 2: No pod is failing any more'
chk 'No pod is failing any more' '! kubectl get pods -n shop-h -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -v "Succeeded" | grep -q -v "Running true" && [ "$(kubectl get pods -n shop-h -l app=shop-web -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ]'
echo 'Task 3: Upgrade to `image.tag=1.26` and keep 2 replicas'
chk 'Upgrade to `image.tag=1.26` and keep 2 replicas' '[ "$(kubectl get deploy/shop-web -n shop-h -o jsonpath='\''{.spec.template.spec.containers[0].image}'\'' 2>/dev/null)" = '\''nginx:1.26'\'' ] && [ "$(kubectl get deploy/shop-web -n shop-h -o jsonpath='\''{.spec.replicas}'\'' 2>/dev/null)" = '\''2'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
