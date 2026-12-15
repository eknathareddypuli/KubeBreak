#!/usr/bin/env bash
# KubeDrill lab pack: Node under disk pressure: pods being evicted (s81-disk-pressure)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Confirm the cause on the node'
chk 'Confirm the cause on the node' 'kubectl get node/worker1 >/dev/null 2>&1'
echo 'Task 2: Free the space the safe way'
chk 'Free the space the safe way' 'true # (simulator-only check)'
echo 'Task 3: Pods running again'
chk 'Pods running again' '[ "$(kubectl get pods -n shop -l app=web -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 3 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
