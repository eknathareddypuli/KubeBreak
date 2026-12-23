#!/usr/bin/env bash
# KubeBreak lab pack: Symptom set: three CreateContainerConfigError pods, three different causes (s232-configerror-three-causes)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: `front` is Ready'
chk '`front` is Ready' '[ "$(kubectl get pods -n triage-k -l app=front -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo 'Task 2: `jobs` is Ready'
chk '`jobs` is Ready' '[ "$(kubectl get pods -n triage-k -l app=jobs -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ] && kubectl get secret/jobs-secret -n triage-k >/dev/null 2>&1'
echo 'Task 3: `mail` is Ready'
chk '`mail` is Ready' '[ "$(kubectl get pods -n triage-k -l app=mail -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ] && [ "$(kubectl get cm/mail-config -n triage-k -o jsonpath='\''{.data.smtp_host}'\'' 2>/dev/null)" = '\''mail.internal'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
