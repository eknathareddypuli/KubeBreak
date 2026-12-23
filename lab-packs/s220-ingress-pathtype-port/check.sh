#!/usr/bin/env bash
# KubeBreak lab pack: Ingress: /api/v1 returns 404 and / returns 503 (s220-ingress-pathtype-port)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Compare the Ingress with the Services'
chk 'Compare the Ingress with the Services' 'kubectl get ingress/store -n shop >/dev/null 2>&1'
echo 'Task 2: `/api` matches by prefix'
chk '`/api` matches by prefix' 'echo "$(kubectl get ingress/store -n shop -o jsonpath='\''{.spec.rules[0].http.paths[*].pathType}'\'' 2>/dev/null)" | grep -Eq -- '\''^Prefix Prefix$'\'''
echo 'Task 3: Both backends use port 80'
chk 'Both backends use port 80' 'echo "$(kubectl get ingress/store -n shop -o jsonpath='\''{.spec.rules[0].http.paths[*].backend.service.port.number}'\'' 2>/dev/null)" | grep -Eq -- '\''^80 80$'\'' && [ "$(kubectl get ingress/store -n shop -o jsonpath='\''{.spec.ingressClassName}'\'' 2>/dev/null)" = '\''nginx'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
