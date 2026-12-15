#!/usr/bin/env bash
# KubeDrill lab pack: Runtime alert: who spawned a shell in production? (s126-runtime-alert)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Write the name of the pod that spawned the shell to `/home/student/finding.txt`'
chk 'Write the name of the pod that spawned the shell to `/home/student/finding.txt`' '[ -f "$HOME/finding.txt" ] && grep -q -F -- '\''report-job-7c4'\'' "$HOME/finding.txt"'
echo 'Task 2: Remove the compromised pod'
chk 'Remove the compromised pod' '! kubectl get pod/report-job-7c4 -n prod-r >/dev/null 2>&1'
echo 'Task 3: Make the `billing` containers read-only'
chk 'Make the `billing` containers read-only' '[ "$(kubectl get deploy/billing -n prod-r -o jsonpath='\''{.spec.template.spec.containers[0].securityContext.readOnlyRootFilesystem}'\'' 2>/dev/null)" = '\''true'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
