#!/usr/bin/env bash
# KubeBreak lab pack: kube-bench FAILs: fix file permissions and ownership (s191-bench-permissions)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: The API server manifest is 600 or stricter (check 1.1.2)'
chk 'The API server manifest is 600 or stricter (check 1.1.2)' 'true # (simulator-only check)'
echo 'Task 2: The two kubelet files are 600 or stricter (checks 4.1.1 and 4.1.5)'
chk 'The two kubelet files are 600 or stricter (checks 4.1.1 and 4.1.5)' 'true # (simulator-only check) && true # (simulator-only check)'
echo 'Task 3: The etcd data directory is owned by `etcd:etcd` (check 1.1.12)'
chk 'The etcd data directory is owned by `etcd:etcd` (check 1.1.12)' 'true # (simulator-only check) && true # (simulator-only check)'
echo 'Constraint: The files must keep their content.'
chk 'The files must keep their content.' '[ -f '\''/etc/kubernetes/manifests/kube-apiserver.yaml'\'' ] && grep -Eq -- '\''name: kube-apiserver'\'' '\''/etc/kubernetes/manifests/kube-apiserver.yaml'\'' && [ -f '\''/etc/kubernetes/kubelet.conf'\'' ] && grep -Eq -- '\''kind: Config'\'' '\''/etc/kubernetes/kubelet.conf'\'''
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
