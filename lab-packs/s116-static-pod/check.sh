#!/usr/bin/env bash
# KubeDrill lab pack: Static pods: fix it in the manifest, not with kubectl (s116-static-pod)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Get the `log-agent` static pod Running'
chk 'Get the `log-agent` static pod Running' '[ "$(kubectl get pods -n ops -l app=log-agent -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo 'Task 2: Give it a memory limit of 64Mi through the manifest'
chk 'Give it a memory limit of 64Mi through the manifest' '[ "$(kubectl get pod/log-agent-cp1 -n ops -o jsonpath='\''{.spec.containers[0].resources.limits.memory}'\'' 2>/dev/null)" = '\''64Mi'\'' ]'
echo 'Task 3: Remove `legacy-cron` permanently'
chk 'Remove `legacy-cron` permanently' '! kubectl get pod/legacy-cron-cp1 -n ops >/dev/null 2>&1'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
