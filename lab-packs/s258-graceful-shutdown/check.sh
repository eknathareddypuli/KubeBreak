#!/usr/bin/env bash
# KubeBreak lab pack: Deploys drop requests: give pods time to drain (s258-graceful-shutdown)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Grace period is 30 seconds'
chk 'Grace period is 30 seconds' '[ "$(kubectl get deploy/api -n ship -o jsonpath='\''{.spec.template.spec.terminationGracePeriodSeconds}'\'' 2>/dev/null)" = '\''30'\'' ]'
echo 'Task 2: A `preStop` exec hook sleeps 10 seconds'
chk 'A `preStop` exec hook sleeps 10 seconds' 'echo "$(kubectl get deploy/api -n ship -o jsonpath='\''{.spec.template.spec.containers[0].lifecycle.preStop.exec.command}'\'' 2>/dev/null)" | grep -Eq -- '\''sleep.*10'\'''
echo 'Task 3: Both replicas are Ready after the change'
chk 'Both replicas are Ready after the change' '[ "$(kubectl get pods -n ship -l app=api -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
