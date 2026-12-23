#!/usr/bin/env bash
# KubeBreak lab pack: Game day: five independent faults in the bazaar (s227-gameday-five)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: `tester` reaches `frontend:80`'
chk '`tester` reaches `frontend:80`' '[ "$(kubectl get pods -n bazaar -l app=frontend -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ] && kubectl exec -n bazaar tester -- wget -qO- -T 3 frontend:80 >/dev/null 2>&1'
echo 'Task 2: `tester` reaches `cart:80`'
chk '`tester` reaches `cart:80`' 'kubectl exec -n bazaar tester -- wget -qO- -T 3 cart:80 >/dev/null 2>&1'
echo 'Task 3: `orders` pod Ready'
chk '`orders` pod Ready' '[ "$(kubectl get pods -n bazaar -l app=orders -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo 'Task 4: `mailer` pod Ready'
chk '`mailer` pod Ready' '[ "$(kubectl get pods -n bazaar -l app=mailer -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo 'Task 5: `search` pod Ready'
chk '`search` pod Ready' '[ "$(kubectl get pods -n bazaar -l app=search -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ] && kubectl get netpol/frontend-lockdown -n bazaar >/dev/null 2>&1'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
