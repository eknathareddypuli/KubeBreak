#!/usr/bin/env bash
# KubeBreak lab pack: Fix the failed API-server checks from a CIS scan (s127-apiserver-bench)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Authorization mode `Node,RBAC`'
chk 'Authorization mode `Node,RBAC`' '[ -f '\''/etc/kubernetes/manifests/kube-apiserver.yaml'\'' ] && grep -q -F -- '\''--authorization-mode=Node,RBAC'\'' '\''/etc/kubernetes/manifests/kube-apiserver.yaml'\'' && [ -f '\''/etc/kubernetes/manifests/kube-apiserver.yaml'\'' ] && grep -Eq -- '\''^(?![\s\S]*AlwaysAllow)'\'' '\''/etc/kubernetes/manifests/kube-apiserver.yaml'\'''
echo 'Task 2: Disable anonymous authentication'
chk 'Disable anonymous authentication' '[ -f '\''/etc/kubernetes/manifests/kube-apiserver.yaml'\'' ] && grep -q -F -- '\''--anonymous-auth=false'\'' '\''/etc/kubernetes/manifests/kube-apiserver.yaml'\'''
echo 'Task 3: Turn profiling off'
chk 'Turn profiling off' '[ -f '\''/etc/kubernetes/manifests/kube-apiserver.yaml'\'' ] && grep -q -F -- '\''--profiling=false'\'' '\''/etc/kubernetes/manifests/kube-apiserver.yaml'\'''
echo 'Constraint: Keep `--tls-cert-file=/etc/kubernetes/pki/apiserver.crt` in the manifest.'
chk 'Keep `--tls-cert-file=/etc/kubernetes/pki/apiserver.crt` in the manifest.' '[ -f '\''/etc/kubernetes/manifests/kube-apiserver.yaml'\'' ] && grep -q -F -- '\''--tls-cert-file=/etc/kubernetes/pki/apiserver.crt'\'' '\''/etc/kubernetes/manifests/kube-apiserver.yaml'\'''
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
