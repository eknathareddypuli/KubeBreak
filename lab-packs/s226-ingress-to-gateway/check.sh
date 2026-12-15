#!/usr/bin/env bash
# KubeDrill lab pack: Migrate an Ingress to the Gateway API (s226-ingress-to-gateway)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Gateway `edge` exists with an HTTP listener on port 80'
chk 'Gateway `edge` exists with an HTTP listener on port 80' '[ "$(kubectl get gateway/edge -n mig -o jsonpath='\''{.spec.gatewayClassName}'\'' 2>/dev/null)" = '\''nginx'\'' ] && [ "$(kubectl get gateway/edge -n mig -o jsonpath='\''{.spec.listeners[0].port}'\'' 2>/dev/null)" = '\''80'\'' ]'
echo 'Task 2: HTTPRoute `site` attaches to `edge` for the host'
chk 'HTTPRoute `site` attaches to `edge` for the host' '[ "$(kubectl get httproute/site -n mig -o jsonpath='\''{.spec.parentRefs[0].name}'\'' 2>/dev/null)" = '\''edge'\'' ] && [ "$(kubectl get httproute/site -n mig -o jsonpath='\''{.spec.hostnames[0]}'\'' 2>/dev/null)" = '\''site.example.com'\'' ]'
echo 'Task 3: `/shop` goes to `shop` and everything else to `landing`'
chk '`/shop` goes to `shop` and everything else to `landing`' 'echo "$(kubectl get httproute/site -n mig -o jsonpath='\''{.spec.rules[*].matches[0].path.value}'\'' 2>/dev/null)" | grep -Eq -- '\''^/shop /$'\'' && echo "$(kubectl get httproute/site -n mig -o jsonpath='\''{.spec.rules[*].backendRefs[0].name}'\'' 2>/dev/null)" | grep -Eq -- '\''^shop landing$'\'''
echo 'Task 4: The old Ingress is gone'
chk 'The old Ingress is gone' '! kubectl get ingress/site -n mig >/dev/null 2>&1'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
