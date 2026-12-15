#!/usr/bin/env bash
# KubeDrill lab pack: Audit log hunt: who is flooding the API server? (s248-audit-api-flood)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: `/home/student/offender.txt` names the noisy ServiceAccount'
chk '`/home/student/offender.txt` names the noisy ServiceAccount' '[ -f "$HOME/offender.txt" ] && grep -q -F -- '\''scraper'\'' "$HOME/offender.txt"'
echo 'Task 2: `POLL_INTERVAL` is 60 and the pod stays Ready'
chk '`POLL_INTERVAL` is 60 and the pod stays Ready' '[ "$(kubectl get deploy/scraper -n metrics -o jsonpath='\''{.spec.template.spec.containers[0].env[0].value}'\'' 2>/dev/null)" = '\''60'\'' ] && [ "$(kubectl get pods -n metrics -l app=scraper -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
