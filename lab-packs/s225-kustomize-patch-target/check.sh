#!/usr/bin/env bash
# KubeDrill lab pack: Kustomize: the patch builds without error and changes nothing (s225-kustomize-patch-target)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Find why the patch does nothing'
chk 'Find why the patch does nothing' '[ -f '\''/root/app/base/deployment.yaml'\'' ] && grep -Eq -- '\''name: webapp'\'' '\''/root/app/base/deployment.yaml'\'''
echo 'Task 2: The patch names the Deployment from the base'
chk 'The patch names the Deployment from the base' '[ -f '\''/root/app/prod/kustomization.yaml'\'' ] && grep -Eq -- '\''name: webapp'\'' '\''/root/app/prod/kustomization.yaml'\'' && [ -f '\''/root/app/base/deployment.yaml'\'' ] && grep -Eq -- '\''replicas: 1'\'' '\''/root/app/base/deployment.yaml'\'''
echo 'Task 3: Apply the overlay: 3 replicas with the tier label'
chk 'Apply the overlay: 3 replicas with the tier label' '[ "$(kubectl get deploy/webapp -n kust-t -o jsonpath='\''{.spec.replicas}'\'' 2>/dev/null)" = '\''3'\'' ] && [ "$(kubectl get deploy/webapp -n kust-t -o jsonpath='\''{.spec.template.metadata.labels.tier}'\'' 2>/dev/null)" = '\''frontend'\'' ] && [ "$(kubectl get pods -n kust-t -l app=webapp -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 3 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
