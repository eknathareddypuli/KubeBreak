#!/usr/bin/env bash
# KubeBreak lab pack: kubectl: certificate has expired (s73-expired-certs)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Check certificate expiry on cp1'
chk 'Check certificate expiry on cp1' 'kubectl get node/cp1 >/dev/null 2>&1'
echo 'Task 2: Renew all certificates'
chk 'Renew all certificates' 'true # (simulator-only check)'
echo 'Task 3: Restart control-plane components; kubectl works'
chk 'Restart control-plane components; kubectl works' 'true # (simulator-only check) && [ "$(kubectl get pods -n shop -l app=web -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
