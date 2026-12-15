#!/usr/bin/env bash
# KubeDrill lab pack: kubectl says connection refused: the API server is down (s175-apiserver-etcd)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Find out why the API server is not running'
chk 'Find out why the API server is not running' '[ -f '\''/etc/kubernetes/manifests/kube-apiserver.yaml'\'' ] && grep -Eq -- '\''etcd-servers=https://127\.0\.0\.1:2379'\'' '\''/etc/kubernetes/manifests/kube-apiserver.yaml'\'''
echo 'Task 2: `kubectl` works again and the API server pod is Ready'
chk '`kubectl` works again and the API server pod is Ready' '[ "$(kubectl get pods -n kube-system -l component=kube-apiserver -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo 'Task 3: Scale `shop` to 3 replicas to prove writes work'
chk 'Scale `shop` to 3 replicas to prove writes work' '[ "$(kubectl get pods -n apiserver-lab -l app=shop -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 3 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
