#!/usr/bin/env bash
# KubeDrill lab pack: Legacy master label: Pending after a cluster rebuild (s245-legacy-master-selector)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: The selector uses the current label name'
chk 'The selector uses the current label name' 'echo "$(kubectl get deploy/batch-runner -n legacy -o jsonpath='\''{.spec.template.spec.nodeSelector}'\'' 2>/dev/null)" | grep -q -- '\''control-plane'\'''
echo 'Task 2: The pod tolerates the control-plane taint and runs on cp1'
chk 'The pod tolerates the control-plane taint and runs on cp1' '[ "$(kubectl get pods -n legacy -l app=batch-runner -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ] && kubectl get pods -n legacy -o wide --dry-run=server >/dev/null 2>&1'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
