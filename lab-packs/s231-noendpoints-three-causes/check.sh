#!/usr/bin/env bash
# KubeDrill lab pack: Symptom set: three Services answer nothing, three different causes (s231-noendpoints-three-causes)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: `tester` reaches `shop:80`'
chk '`tester` reaches `shop:80`' 'kubectl exec -n triage-s tester -- wget -qO- -T 3 shop:80 >/dev/null 2>&1'
echo 'Task 2: `tester` reaches `blog:80`'
chk '`tester` reaches `blog:80`' 'kubectl exec -n triage-s tester -- wget -qO- -T 3 blog:80 >/dev/null 2>&1'
echo 'Task 3: `tester` reaches `docs:80`'
chk '`tester` reaches `docs:80`' 'kubectl exec -n triage-s tester -- wget -qO- -T 3 docs:80 >/dev/null 2>&1'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
