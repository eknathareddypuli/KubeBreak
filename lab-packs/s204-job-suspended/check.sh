#!/usr/bin/env bash
# KubeBreak lab pack: The Job exists but never runs: suspended (s204-job-suspended)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Find why no pod was created'
chk 'Find why no pod was created' 'kubectl get job/nightly-report -n jobs-lab >/dev/null 2>&1'
echo 'Task 2: The Job is released and completes'
chk 'The Job is released and completes' '[ "$(kubectl get job/nightly-report -n jobs-lab -o jsonpath='\''{.spec.suspend}'\'' 2>/dev/null)" = '\''false'\'' ] && [ "$(kubectl get job/nightly-report -n jobs-lab -o jsonpath='\''{.status.succeeded}'\'' 2>/dev/null)" = '\''1'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
