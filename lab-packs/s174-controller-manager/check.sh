#!/usr/bin/env bash
# KubeBreak lab pack: A Deployment creates no ReplicaSet (s174-controller-manager)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Find the component that is down and read why'
chk 'Find the component that is down and read why' '[ -f '\''/etc/kubernetes/manifests/kube-controller-manager.yaml'\'' ] && grep -Eq -- '\''cluster-signing-key-file=/etc/kubernetes/pki/ca\.key(\s|$)'\'' '\''/etc/kubernetes/manifests/kube-controller-manager.yaml'\'''
echo 'Task 2: The controller manager is Running'
chk 'The controller manager is Running' '[ "$(kubectl get pods -n kube-system -l component=kube-controller-manager -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo 'Task 3: `api` has a ReplicaSet and 2 Ready pods'
chk '`api` has a ReplicaSet and 2 Ready pods' '[ "$(kubectl get pods -n cm-lab -l app=api -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
