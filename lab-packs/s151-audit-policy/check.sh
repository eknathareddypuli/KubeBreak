#!/usr/bin/env bash
# KubeBreak lab pack: Write the audit policy: log secret access, but never its content (s151-audit-policy)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: The policy omits `RequestReceived` and ends with a `Metadata` catch-all'
chk 'The policy omits `RequestReceived` and ends with a `Metadata` catch-all' '[ -f '\''/etc/kubernetes/audit-policy.yaml'\'' ] && grep -Eq -- '\''omitStages:\s*\n\s*-\s*"?RequestReceived"?'\'' '\''/etc/kubernetes/audit-policy.yaml'\'' && [ -f '\''/etc/kubernetes/audit-policy.yaml'\'' ] && grep -Eq -- '\''-\s*level:\s*Metadata\s*$'\'' '\''/etc/kubernetes/audit-policy.yaml'\'''
echo 'Task 2: Secrets and ConfigMaps are `Metadata`, RBAC resources are `RequestResponse`, and no rule logs secrets with a body'
chk 'Secrets and ConfigMaps are `Metadata`, RBAC resources are `RequestResponse`, and no rule logs secrets with a body' '[ -f '\''/etc/kubernetes/audit-policy.yaml'\'' ] && grep -Eq -- '\''level:\s*Metadata[\s\S]{0,160}?secrets'\'' '\''/etc/kubernetes/audit-policy.yaml'\'' && [ -f '\''/etc/kubernetes/audit-policy.yaml'\'' ] && grep -Eq -- '\''level:\s*RequestResponse[\s\S]{0,160}?rbac\.authorization\.k8s\.io'\'' '\''/etc/kubernetes/audit-policy.yaml'\'' && [ -f '\''/etc/kubernetes/audit-policy.yaml'\'' ] && ! grep -Eq -- '\''level:\s*(Request|RequestResponse)\s*\n(\s+[a-z]+:[^\n]*\n){0,4}\s+resources:[^\n]*\n[^\n]*secrets'\'' '\''/etc/kubernetes/audit-policy.yaml'\'''
echo 'Task 3: The API server loads the policy and writes a log, with both paths mounted'
chk 'The API server loads the policy and writes a log, with both paths mounted' '[ -f '\''/etc/kubernetes/manifests/kube-apiserver.yaml'\'' ] && grep -Eq -- '\''--audit-policy-file=/etc/kubernetes/audit-policy.yaml'\'' '\''/etc/kubernetes/manifests/kube-apiserver.yaml'\'' && [ -f '\''/etc/kubernetes/manifests/kube-apiserver.yaml'\'' ] && grep -Eq -- '\''--audit-log-path=/var/log/kubernetes/audit/audit.log'\'' '\''/etc/kubernetes/manifests/kube-apiserver.yaml'\'' && [ -f '\''/etc/kubernetes/manifests/kube-apiserver.yaml'\'' ] && grep -Eq -- '\''mountPath:\s*/etc/kubernetes/audit-policy.yaml'\'' '\''/etc/kubernetes/manifests/kube-apiserver.yaml'\'' && [ -f '\''/etc/kubernetes/manifests/kube-apiserver.yaml'\'' ] && grep -Eq -- '\''mountPath:\s*/var/log/kubernetes/audit'\'' '\''/etc/kubernetes/manifests/kube-apiserver.yaml'\'''
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
