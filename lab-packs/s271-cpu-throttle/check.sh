#!/usr/bin/env bash
# KubeBreak lab pack: Slow but not crashing: a CPU limit is throttling the API (s271-cpu-throttle)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: CPU request is 250m and there is no CPU limit'
chk 'CPU request is 250m and there is no CPU limit' '[ "$(kubectl get deploy/api -n lat -o jsonpath='\''{.spec.template.spec.containers[0].resources.requests.cpu}'\'' 2>/dev/null)" = '\''250m'\'' ] && [ "$(kubectl get deploy/api -n lat -o jsonpath='\''{.spec.template.spec.containers[0].resources.limits.cpu}'\'' 2>/dev/null)" = '\'''\'' ]'
echo 'Task 2: The memory limit is untouched and pods are Ready'
chk 'The memory limit is untouched and pods are Ready' '[ "$(kubectl get deploy/api -n lat -o jsonpath='\''{.spec.template.spec.containers[0].resources.limits.memory}'\'' 2>/dev/null)" = '\''256Mi'\'' ] && [ "$(kubectl get pods -n lat -l app=api -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
