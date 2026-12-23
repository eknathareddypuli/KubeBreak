#!/usr/bin/env bash
# KubeBreak lab pack: Generate YAML, edit it, apply it (s268-dry-run-edit)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: The file exists and mentions the CPU limit'
chk 'The file exists and mentions the CPU limit' '[ -f "$HOME/report.yaml" ] && grep -Eq -- '\''200m'\'' "$HOME/report.yaml"'
echo 'Task 2: The Deployment has 2 replicas and the limit'
chk 'The Deployment has 2 replicas and the limit' '[ "$(kubectl get deploy/report -n gen -o jsonpath='\''{.spec.replicas}'\'' 2>/dev/null)" = '\''2'\'' ] && [ "$(kubectl get deploy/report -n gen -o jsonpath='\''{.spec.template.spec.containers[0].resources.limits.cpu}'\'' 2>/dev/null)" = '\''200m'\'' ] && [ "$(kubectl get pods -n gen -l app=report -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
