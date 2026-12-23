#!/usr/bin/env bash
# KubeBreak lab pack: A memory-backed emptyDir with no ceiling (s262-emptydir-memory)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: The volume is capped at 64Mi'
chk 'The volume is capped at 64Mi' '[ "$(kubectl get deploy/scratch -n cache -o jsonpath='\''{.spec.template.spec.volumes[0].emptyDir.sizeLimit}'\'' 2>/dev/null)" = '\''64Mi'\'' ]'
echo 'Task 2: The container requests 128Mi and is limited to 256Mi'
chk 'The container requests 128Mi and is limited to 256Mi' '[ "$(kubectl get deploy/scratch -n cache -o jsonpath='\''{.spec.template.spec.containers[0].resources.limits.memory}'\'' 2>/dev/null)" = '\''256Mi'\'' ] && [ "$(kubectl get deploy/scratch -n cache -o jsonpath='\''{.spec.template.spec.containers[0].resources.requests.memory}'\'' 2>/dev/null)" = '\''128Mi'\'' ] && [ "$(kubectl get pods -n cache -l app=scratch -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
