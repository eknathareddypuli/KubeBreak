#!/usr/bin/env bash
# KubeBreak lab pack: Ingress that never serves: class, TLS Secret, backend port (s247-ingress-three-faults)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: The Ingress selects IngressClass `nginx`'
chk 'The Ingress selects IngressClass `nginx`' '[ "$(kubectl get ingress/site -n edge -o jsonpath='\''{.spec.ingressClassName}'\'' 2>/dev/null)" = '\''nginx'\'' ]'
echo 'Task 2: The TLS Secret `site-tls` exists in `edge`'
chk 'The TLS Secret `site-tls` exists in `edge`' 'kubectl get secret/site-tls -n edge >/dev/null 2>&1'
echo 'Task 3: The backend port matches the Service (80)'
chk 'The backend port matches the Service (80)' '[ "$(kubectl get ingress/site -n edge -o jsonpath='\''{.spec.rules[0].http.paths[0].backend.service.port.number}'\'' 2>/dev/null)" = '\''80'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
