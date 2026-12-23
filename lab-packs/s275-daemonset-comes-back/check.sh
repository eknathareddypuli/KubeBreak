#!/usr/bin/env bash
# KubeBreak lab pack: The agent pod comes back every time you delete it (s275-daemonset-comes-back)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: No `agent` pod runs on `worker2`, and the DaemonSet still exists and runs elsewhere'
chk 'No `agent` pod runs on `worker2`, and the DaemonSet still exists and runs elsewhere' '[ "$(kubectl get pods -n agents --field-selector spec.nodeName=worker2 --no-headers 2>/dev/null | wc -l)" -eq 0 ] && kubectl get ds/agent -n agents >/dev/null 2>&1 && [ "$(kubectl get pods -n agents -l app=agent -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
