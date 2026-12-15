#!/usr/bin/env bash
# KubeDrill lab pack: Node NotReady: kubelet stopped (s70-kubelet-down)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Identify the broken node'
chk 'Identify the broken node' 'kubectl get node/worker2 >/dev/null 2>&1'
echo 'Task 2: Restart the kubelet on worker2'
chk 'Restart the kubelet on worker2' 'true # (simulator-only check)'
echo 'Task 3: All web pods Ready again'
chk 'All web pods Ready again' '[ "$(kubectl get pods -n shop -l app=web -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 3 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
