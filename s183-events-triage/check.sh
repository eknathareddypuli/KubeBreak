#!/usr/bin/env bash
# KubeDrill lab pack: Five warnings in the namespace: find the one that matters (s183-events-triage)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Record the missing object that blocks the `shop` pods'
chk 'Record the missing object that blocks the `shop` pods' '[ -f '\''/root/culprit.txt'\'' ] && grep -Eq -- '\''shop-config'\'' '\''/root/culprit.txt'\'''
echo 'Task 2: Make `shop` healthy with two ready pods'
chk 'Make `shop` healthy with two ready pods' '[ "$(kubectl get pods -n events-lab -l app=shop -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ] && [ "$(kubectl get endpoints shop -n events-lab -o jsonpath='\''{.subsets[*].addresses[*].ip}'\'' 2>/dev/null | wc -w)" -ge 2 ]'
echo 'Constraint: Leave the other teams'\'' workloads alone.'
chk 'Leave the other teams'\'' workloads alone.' 'kubectl get deploy/legacy-report -n events-lab >/dev/null 2>&1 && kubectl get deploy/metrics-agent-old -n events-lab >/dev/null 2>&1 && kubectl get deploy/big-batch -n events-lab >/dev/null 2>&1'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
