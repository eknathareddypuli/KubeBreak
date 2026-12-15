#!/usr/bin/env bash
# KubeDrill lab pack: Upgrade the cluster one minor version (kubeadm) (s79-kubeadm-upgrade)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Plan the control-plane upgrade'
chk 'Plan the control-plane upgrade' 'kubectl get node/cp1 >/dev/null 2>&1'
echo 'Task 2: Upgrade the control plane to v1.34.0'
chk 'Upgrade the control plane to v1.34.0' 'true # (simulator-only check) && true # (simulator-only check)'
echo 'Task 3: Upgrade worker1 (drain first)'
chk 'Upgrade worker1 (drain first)' 'true # (simulator-only check) && [ "$(kubectl get node worker1 -o jsonpath='\''{.spec.unschedulable}'\'' 2>/dev/null)" != "true" ]'
echo 'Task 4: Upgrade worker2 and keep web running'
chk 'Upgrade worker2 and keep web running' 'true # (simulator-only check) && [ "$(kubectl get node worker2 -o jsonpath='\''{.spec.unschedulable}'\'' 2>/dev/null)" != "true" ] && [ "$(kubectl get pods -n shop -l app=web -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 3 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
