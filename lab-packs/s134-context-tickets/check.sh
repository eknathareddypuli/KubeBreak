#!/usr/bin/env bash
# KubeBreak lab pack: Three tickets, three contexts: switch first, then act (s134-context-tickets)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Ticket A: context `eu`, scale `web` to 4'
chk 'Ticket A: context `eu`, scale `web` to 4' '[ "$(kubectl get deployment/web -n eu -o jsonpath='\''{.spec.replicas}'\'' 2>/dev/null)" = '\''4'\'' ]'
echo 'Task 2: Ticket B: context `us`, delete the stuck pod `migrate`'
chk 'Ticket B: context `us`, delete the stuck pod `migrate`' '! kubectl get pod/migrate -n us >/dev/null 2>&1'
echo 'Task 3: Ticket C: context `stg`, create ConfigMap `flags` (FEATURE=on)'
chk 'Ticket C: context `stg`, create ConfigMap `flags` (FEATURE=on)' '[ "$(kubectl get configmap/flags -n stg -o jsonpath='\''{.data.FEATURE}'\'' 2>/dev/null)" = '\''on'\'' ] && [ "$(kubectl config current-context)" = '\''stg'\'' ]'
echo 'Constraint: Nothing else changes: `web` in `us` stays at 2 and in `stg` at 1.'
chk 'Nothing else changes: `web` in `us` stays at 2 and in `stg` at 1.' '[ "$(kubectl get deployment/web -n us -o jsonpath='\''{.spec.replicas}'\'' 2>/dev/null)" = '\''2'\'' ] && [ "$(kubectl get deployment/web -n stg -o jsonpath='\''{.spec.replicas}'\'' 2>/dev/null)" = '\''1'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
