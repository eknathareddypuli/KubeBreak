#!/usr/bin/env bash
# KubeDrill lab pack: A noisy namespace: fix the one real fault, leave the rest alone (s233-noisy-namespace)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: `tester` reaches `checkout:80`'
chk '`tester` reaches `checkout:80`' 'kubectl exec -n depot tester -- wget -qO- -T 3 checkout:80 >/dev/null 2>&1'
echo 'Task 2: The decoys are untouched'
chk 'The decoys are untouched' '[ "$(kubectl get cronjob/audit-export -n depot -o jsonpath='\''{.spec.suspend}'\'' 2>/dev/null)" = '\''true'\'' ] && kubectl get job/migrate-v2 -n depot >/dev/null 2>&1 && [ "$(kubectl get deploy/gpu-batch -n depot -o jsonpath='\''{.spec.template.spec.nodeSelector.accelerator}'\'' 2>/dev/null)" = '\''gpu'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
