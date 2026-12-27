#!/usr/bin/env bash
# KubeBreak lab pack: Chain: reachable from one namespace, not from another (s286-chain-cross-ns)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: `tester` in `front` reaches `api.back`'
chk '`tester` in `front` reaches `api.back`' 'kubectl exec -n front tester -- wget -qO- -T 3 api.back:80 >/dev/null 2>&1'
echo 'Task 2: `intruder` in `other` is still blocked'
chk '`intruder` in `other` is still blocked' '! kubectl exec -n other intruder -- wget -qO- -T 3 api.back:80 >/dev/null 2>&1'
echo 'Constraint: The `default-deny` policy stays.'
chk 'The `default-deny` policy stays.' 'kubectl get networkpolicy/default-deny -n back >/dev/null 2>&1'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
