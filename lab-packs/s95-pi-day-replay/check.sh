#!/usr/bin/env bash
# KubeBreak lab pack: Incident: the Pi-Day replay (s95-pi-day-replay)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Layer 1: certificates renewed, kubectl works'
chk 'Layer 1: certificates renewed, kubectl works' 'true # (simulator-only check)'
echo 'Task 2: Layer 2: restore the webhook backend'
chk 'Layer 2: restore the webhook backend' '[ "$(kubectl get pods -n shop -l app=web -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ] && kubectl get validatingwebhookconfiguration/policy-guard >/dev/null 2>&1'
echo 'Task 3: Layer 3: free the stuck namespace'
chk 'Layer 3: free the stuck namespace' '! kubectl get namespace/legacy >/dev/null 2>&1'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
