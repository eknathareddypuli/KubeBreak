#!/usr/bin/env bash
# KubeDrill lab pack: Restore the one deleted object from last night's backup, not all of them (s236-selective-restore)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: `api` is Ready again with 2 replicas'
chk '`api` is Ready again with 2 replicas' '[ "$(kubectl get pods -n ledger -l app=api -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ]'
echo 'Task 2: The live ConfigMap `settings` still says `MODE: new`'
chk 'The live ConfigMap `settings` still says `MODE: new`' '[ "$(kubectl get cm/settings -n ledger -o jsonpath='\''{.data.MODE}'\'' 2>/dev/null)" = '\''new'\'' ]'
echo 'Task 3: `tester` reaches `api:80`'
chk '`tester` reaches `api:80`' 'kubectl exec -n ledger tester -- wget -qO- -T 3 api:80 >/dev/null 2>&1'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
