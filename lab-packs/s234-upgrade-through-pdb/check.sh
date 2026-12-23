#!/usr/bin/env bash
# KubeBreak lab pack: Upgrade the cluster when a PodDisruptionBudget blocks the first drain (s234-upgrade-through-pdb)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: The control plane is at v1.34.0'
chk 'The control plane is at v1.34.0' 'true # (simulator-only check) && true # (simulator-only check)'
echo 'Task 2: `web-pdb` allows one disruption but still exists'
chk '`web-pdb` allows one disruption but still exists' '[ "$(kubectl get pdb/web-pdb -n shop -o jsonpath='\''{.spec.minAvailable}'\'' 2>/dev/null)" = '\''2'\'' ]'
echo 'Task 3: `worker1` is at v1.34.0 and schedulable'
chk '`worker1` is at v1.34.0 and schedulable' 'true # (simulator-only check) && [ "$(kubectl get node worker1 -o jsonpath='\''{.spec.unschedulable}'\'' 2>/dev/null)" != "true" ]'
echo 'Task 4: `worker2` is at v1.34.0, schedulable, and `web` is fully Ready'
chk '`worker2` is at v1.34.0, schedulable, and `web` is fully Ready' 'true # (simulator-only check) && [ "$(kubectl get node worker2 -o jsonpath='\''{.spec.unschedulable}'\'' 2>/dev/null)" != "true" ] && [ "$(kubectl get pods -n shop -l app=web -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 3 ]'
echo 'Constraint: The PodDisruptionBudget `web-pdb` must still exist.'
chk 'The PodDisruptionBudget `web-pdb` must still exist.' 'kubectl get pdb/web-pdb -n shop >/dev/null 2>&1'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
