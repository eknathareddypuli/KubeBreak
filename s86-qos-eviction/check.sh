#!/usr/bin/env bash
# KubeDrill lab pack: Memory pressure: who gets evicted first? (s86-qos-eviction)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Cap the memory hog'
chk 'Cap the memory hog' '[ "$(kubectl get deployment/batchjob -n shop -o jsonpath='\''{.spec.template.spec.containers[0].resources.limits.memory}'\'' 2>/dev/null)" = '\''256Mi'\'' ] && true # (simulator-only check)'
echo 'Task 2: Make api Guaranteed (requests = limits)'
chk 'Make api Guaranteed (requests = limits)' '[ "$(kubectl get deployment/api -n shop -o jsonpath='\''{.spec.template.spec.containers[0].resources.limits.memory}'\'' 2>/dev/null)" = '\''128Mi'\'' ] && [ "$(kubectl get deployment/api -n shop -o jsonpath='\''{.spec.template.spec.containers[0].resources.requests.memory}'\'' 2>/dev/null)" = '\''128Mi'\'' ]'
echo 'Task 3: Both workloads healthy again'
chk 'Both workloads healthy again' '[ "$(kubectl get pods -n shop -l app=api -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ] && [ "$(kubectl get pods -n shop -l app=batchjob -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
