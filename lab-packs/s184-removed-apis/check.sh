#!/usr/bin/env bash
# KubeBreak lab pack: Manifests from the old cluster: removed API versions (s184-removed-apis)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Update the Deployment manifest and apply it'
chk 'Update the Deployment manifest and apply it' '[ "$(kubectl get pods -n api-lab -l app=shop -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ] && [ -f '\''/root/old/deploy.yaml'\'' ] && ! grep -Eq -- '\''v1beta1'\'' '\''/root/old/deploy.yaml'\'''
echo 'Task 2: Update the Ingress manifest and apply it'
chk 'Update the Ingress manifest and apply it' '[ "$(kubectl get ingress/shop -n api-lab -o jsonpath='\''{.spec.rules[0].http.paths[0].backend.service.name}'\'' 2>/dev/null)" = '\''shop'\'' ] && [ -f '\''/root/old/ingress.yaml'\'' ] && ! grep -Eq -- '\''v1beta1'\'' '\''/root/old/ingress.yaml'\'''
echo 'Task 3: Update the CronJob manifest and apply it'
chk 'Update the CronJob manifest and apply it' 'kubectl get cronjob/cleanup -n api-lab >/dev/null 2>&1 && [ -f '\''/root/old/cronjob.yaml'\'' ] && ! grep -Eq -- '\''v1beta1'\'' '\''/root/old/cronjob.yaml'\'''
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
