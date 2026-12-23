#!/usr/bin/env bash
# KubeBreak lab pack: Service targetPort by name: no endpoints (s186-named-port)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Find the declared port name'
chk 'Find the declared port name' '[ "$(kubectl get svc/api -n port-lab -o jsonpath='\''{.spec.ports[0].targetPort}'\'' 2>/dev/null)" = '\''web'\'' ]'
echo 'Task 2: `api` has two endpoints'
chk '`api` has two endpoints' '[ "$(kubectl get endpoints api -n port-lab -o jsonpath='\''{.subsets[*].addresses[*].ip}'\'' 2>/dev/null | wc -w)" -ge 2 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
