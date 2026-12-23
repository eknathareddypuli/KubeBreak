#!/usr/bin/env bash
# KubeBreak lab pack: `kubectl top` says "Metrics API not available" (s179-metrics-server)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Find out why metrics-server is not Ready and fix it'
chk 'Find out why metrics-server is not Ready and fix it' '[ "$(kubectl get pods -n kube-system -l k8s-app=metrics-server -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo 'Task 2: Save the node usage to `/root/nodes-usage.txt`'
chk 'Save the node usage to `/root/nodes-usage.txt`' '[ -f '\''/root/nodes-usage.txt'\'' ] && grep -Eq -- '\''cp1\s+\d+m'\'' '\''/root/nodes-usage.txt'\'''
echo 'Constraint: Do not delete the metrics-server Deployment.'
chk 'Do not delete the metrics-server Deployment.' 'kubectl get deploy/metrics-server -n kube-system >/dev/null 2>&1'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
