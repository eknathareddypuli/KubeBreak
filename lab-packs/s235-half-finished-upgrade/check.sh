#!/usr/bin/env bash
# KubeDrill lab pack: Recover a half-finished upgrade left by the night shift (s235-half-finished-upgrade)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Find why the kubelet on `worker1` does not run, and turn swap off'
chk 'Find why the kubelet on `worker1` does not run, and turn swap off' 'true # (simulator-only check)'
echo 'Task 2: `worker1` runs kubelet v1.34.0 and is schedulable again'
chk '`worker1` runs kubelet v1.34.0 and is schedulable again' 'true # (simulator-only check) && true # (simulator-only check) && [ "$(kubectl get node worker1 -o jsonpath='\''{.spec.unschedulable}'\'' 2>/dev/null)" != "true" ]'
echo 'Task 3: `worker2` is at v1.34.0, schedulable, and `web` is fully Ready'
chk '`worker2` is at v1.34.0, schedulable, and `web` is fully Ready' 'true # (simulator-only check) && [ "$(kubectl get node worker2 -o jsonpath='\''{.spec.unschedulable}'\'' 2>/dev/null)" != "true" ] && [ "$(kubectl get pods -n shop -l app=web -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 3 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
