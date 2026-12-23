#!/usr/bin/env bash
# KubeBreak lab pack: Mixed five: small tasks, one clock (s269-exam-mixed-five)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: `front` runs 4 replicas and has label `tier=web`'
chk '`front` runs 4 replicas and has label `tier=web`' '[ "$(kubectl get pods -n mix -l app=front -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 4 ] && [ "$(kubectl get deploy/front -n mix -o jsonpath='\''{.metadata.labels.tier}'\'' 2>/dev/null)" = '\''web'\'' ]'
echo 'Task 2: `back` uses `nginx:1.26` and Service `back` maps 8080 to 80'
chk '`back` uses `nginx:1.26` and Service `back` maps 8080 to 80' '[ "$(kubectl get deploy/back -n mix -o jsonpath='\''{.spec.template.spec.containers[0].image}'\'' 2>/dev/null)" = '\''nginx:1.26'\'' ] && [ "$(kubectl get svc/back -n mix -o jsonpath='\''{.spec.ports[0].targetPort}'\'' 2>/dev/null)" = '\''80'\'' ]'
echo 'Task 3: ConfigMap `limits` has `max=10`'
chk 'ConfigMap `limits` has `max=10`' '[ "$(kubectl get cm/limits -n mix -o jsonpath='\''{.data.max}'\'' 2>/dev/null)" = '\''10'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
