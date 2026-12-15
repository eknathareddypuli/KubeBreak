#!/usr/bin/env bash
# KubeDrill lab pack: kube-proxy crash-loops after a config change (s176-kube-proxy-mode)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Read the kube-proxy logs and fix the mode in the ConfigMap'
chk 'Read the kube-proxy logs and fix the mode in the ConfigMap' 'echo "$(kubectl get configmap/kube-proxy -n kube-system -o jsonpath='\''{.data.config\.conf}'\'' 2>/dev/null)" | grep -Eq -- '\''mode: "?(iptables|ipvs)"?(\n|$)'\'''
echo 'Task 2: Every kube-proxy pod is Ready'
chk 'Every kube-proxy pod is Ready' '[ "$(kubectl get pods -n kube-system -l k8s-app=kube-proxy -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 5 ]'
echo 'Constraint: Do not delete the kube-proxy DaemonSet.'
chk 'Do not delete the kube-proxy DaemonSet.' 'kubectl get ds/kube-proxy -n kube-system >/dev/null 2>&1'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
