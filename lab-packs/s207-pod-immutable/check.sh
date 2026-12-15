#!/usr/bin/env bash
# KubeDrill lab pack: A bare Pod refuses the new CPU limit (s207-pod-immutable)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Read why the apply is refused'
chk 'Read why the apply is refused' 'kubectl get pod/batch-runner -n podimm-lab >/dev/null 2>&1'
echo 'Task 2: `batch-runner` runs with the 200m limit'
chk '`batch-runner` runs with the 200m limit' '[ "$(kubectl get pod/batch-runner -n podimm-lab -o jsonpath='\''{.spec.containers[0].resources.limits.cpu}'\'' 2>/dev/null)" = '\''200m'\'' ] && [ "$(kubectl get pods -n podimm-lab -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
