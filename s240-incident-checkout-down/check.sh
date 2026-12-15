#!/usr/bin/env bash
# KubeDrill lab pack: Incident: checkout is down (three faults) (s240-incident-checkout-down)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: `checkout` has 2 Ready pods'
chk '`checkout` has 2 Ready pods' '[ "$(kubectl get pods -n store -l app=checkout -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ]'
echo 'Task 2: Service `checkout` selects the pods'
chk 'Service `checkout` selects the pods' '[ "$(kubectl get service/checkout -n store -o jsonpath='\''{.spec.selector.app}'\'' 2>/dev/null)" = '\''checkout'\'' ]'
echo 'Task 3: `web` can reach `checkout:80` and `intruder` still cannot'
chk '`web` can reach `checkout:80` and `intruder` still cannot' 'kubectl exec -n store web -- wget -qO- -T 3 checkout:80 >/dev/null 2>&1 && ! kubectl exec -n store intruder -- wget -qO- -T 3 checkout:80 >/dev/null 2>&1'
echo 'Constraint: The NetworkPolicy `lockdown` must still exist.'
chk 'The NetworkPolicy `lockdown` must still exist.' 'kubectl get networkpolicy/lockdown -n store >/dev/null 2>&1'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
