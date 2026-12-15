#!/usr/bin/env bash
# KubeDrill lab pack: Incident: two workers down at once (s96-two-nodes-down)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: worker1: find the kubelet failure'
chk 'worker1: find the kubelet failure' 'true # (simulator-only check)'
echo 'Task 2: worker1: kubelet running, node Ready'
chk 'worker1: kubelet running, node Ready' 'true # (simulator-only check)'
echo 'Task 3: worker2: free disk safely'
chk 'worker2: free disk safely' 'true # (simulator-only check)'
echo 'Task 4: web fully Ready'
chk 'web fully Ready' '[ "$(kubectl get pods -n shop -l app=web -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 6 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
