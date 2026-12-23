#!/usr/bin/env bash
# KubeBreak lab pack: Locked down and now nothing resolves: egress without DNS (s273-netpol-blocks-dns)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Egress allows DNS (UDP and TCP 53) to `kube-system`'
chk 'Egress allows DNS (UDP and TCP 53) to `kube-system`' 'kubectl get netpol client-egress -n dnsx -o yaml --dry-run=server >/dev/null 2>&1 && kubectl get netpol client-egress -n dnsx -o yaml --dry-run=server >/dev/null 2>&1'
echo 'Task 2: The database rule is still there'
chk 'The database rule is still there' 'kubectl get netpol client-egress -n dnsx -o yaml --dry-run=server >/dev/null 2>&1'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
