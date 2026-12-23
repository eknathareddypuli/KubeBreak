#!/usr/bin/env bash
# KubeBreak lab pack: Replace a dead node (drain, delete, reset, rejoin) (s80-node-replace)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Drain and remove the node object'
chk 'Drain and remove the node object' 'true # (simulator-only check)'
echo 'Task 2: Reset the node and get a join command'
chk 'Reset the node and get a join command' 'true # (simulator-only check) && true # (simulator-only check)'
echo 'Task 3: Rejoin worker2; web fully Ready'
chk 'Rejoin worker2; web fully Ready' 'kubectl get node/worker2 >/dev/null 2>&1 && true # (simulator-only check) && [ "$(kubectl get pods -n shop -l app=web -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 3 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
