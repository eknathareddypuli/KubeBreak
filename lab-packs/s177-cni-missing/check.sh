#!/usr/bin/env bash
# KubeBreak lab pack: Every new pod is stuck in ContainerCreating (s177-cni-missing)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Read the pod events and find what is missing'
chk 'Read the pod events and find what is missing' '[ -f '\''/etc/cni/net.d/10-bridge.conflist'\'' ] && grep -Eq -- '\''"cniVersion"'\'' '\''/etc/cni/net.d/10-bridge.conflist'\'''
echo 'Task 2: Both `web` pods are Ready'
chk 'Both `web` pods are Ready' '[ "$(kubectl get pods -n cni-lab -l app=web -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
