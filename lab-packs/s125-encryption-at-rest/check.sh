#!/usr/bin/env bash
# KubeBreak lab pack: Encrypt Secrets at rest in etcd (s125-encryption-at-rest)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Write `/etc/kubernetes/enc/enc.yaml`: `secrets` encrypted with `aescbc`, `identity` last'
chk 'Write `/etc/kubernetes/enc/enc.yaml`: `secrets` encrypted with `aescbc`, `identity` last' '[ -f '\''/etc/kubernetes/enc/enc.yaml'\'' ] && grep -Eq -- '\''secrets[\s\S]*aescbc[\s\S]*identity'\'' '\''/etc/kubernetes/enc/enc.yaml'\'''
echo 'Task 2: Use a real 32-byte key (base64), not a placeholder'
chk 'Use a real 32-byte key (base64), not a placeholder' '[ -f '\''/etc/kubernetes/enc/enc.yaml'\'' ] && grep -Eq -- '\''secret:\s+[A-Za-z0-9+/]{43}='\'' '\''/etc/kubernetes/enc/enc.yaml'\'''
echo 'Task 3: Tell the API server: flag and a volume for the file'
chk 'Tell the API server: flag and a volume for the file' '[ -f '\''/etc/kubernetes/manifests/kube-apiserver.yaml'\'' ] && grep -q -F -- '\''--encryption-provider-config=/etc/kubernetes/enc/enc.yaml'\'' '\''/etc/kubernetes/manifests/kube-apiserver.yaml'\'' && [ -f '\''/etc/kubernetes/manifests/kube-apiserver.yaml'\'' ] && grep -q -F -- '\''mountPath: /etc/kubernetes/enc'\'' '\''/etc/kubernetes/manifests/kube-apiserver.yaml'\'' && [ -f '\''/etc/kubernetes/manifests/kube-apiserver.yaml'\'' ] && grep -q -F -- '\''path: /etc/kubernetes/enc'\'' '\''/etc/kubernetes/manifests/kube-apiserver.yaml'\'''
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
