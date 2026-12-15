#!/usr/bin/env bash
# KubeDrill lab pack: Incident: the night deploy that stalled (s241-incident-night-deploy)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: The bad rollout is rolled back and 3 pods are Ready'
chk 'The bad rollout is rolled back and 3 pods are Ready' '[ -n "$(kubectl get deploy/api -n night -o jsonpath='\''{.spec.template.spec.containers[0].image}'\'' 2>/dev/null)" ] && [ "$(kubectl get deploy/api -n night -o jsonpath='\''{.spec.template.spec.containers[0].image}'\'' 2>/dev/null)" != '\''nginx:1.99-bad'\'' ] && [ "$(kubectl get pods -n night -l app=api -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 3 ]'
echo 'Task 2: `api` runs `nginx:1.26` with exactly 3 Ready pods'
chk '`api` runs `nginx:1.26` with exactly 3 Ready pods' '[ "$(kubectl get deploy/api -n night -o jsonpath='\''{.spec.template.spec.containers[0].image}'\'' 2>/dev/null)" = '\''nginx:1.26'\'' ] && [ "$(kubectl get pods -n night -l app=api -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 3 ] && [ "$(kubectl get pods -n night -l app=api -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -le 3 ] && ! kubectl get events -n night 2>/dev/null | grep -qi "exceeded quota"'
echo 'Task 3: The change is recorded on the Deployment'
chk 'The change is recorded on the Deployment' '[ -n "$(kubectl get deploy/api -n night -o jsonpath='\''{.metadata.annotations.kubernetes\.io/change-cause}'\'' 2>/dev/null)" ]'
echo 'Constraint: ResourceQuota `pods-cap` must still allow 4 pods.'
chk 'ResourceQuota `pods-cap` must still allow 4 pods.' '[ "$(kubectl get resourcequota/pods-cap -n night -o jsonpath='\''{.spec.hard.pods}'\'' 2>/dev/null)" = '\''4'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
