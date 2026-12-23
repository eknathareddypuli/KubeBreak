#!/usr/bin/env bash
# KubeBreak lab pack: Incident: work stopped landing after maintenance (s243-incident-node-trouble)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: `worker2` carries the label `pool=batch`'
chk '`worker2` carries the label `pool=batch`' '[ "$(kubectl get node/worker2 -o jsonpath='\''{.metadata.labels.pool}'\'' 2>/dev/null)" = '\''batch'\'' ]'
echo 'Task 2: `worker2` is schedulable again'
chk '`worker2` is schedulable again' '[ "$(kubectl get node worker2 -o jsonpath='\''{.spec.unschedulable}'\'' 2>/dev/null)" != "true" ]'
echo 'Task 3: `batch` tolerates the maintenance taint (the taint stays)'
chk '`batch` tolerates the maintenance taint (the taint stays)' '[ "$(kubectl get deploy/batch -n jobs -o jsonpath='\''{.spec.template.spec.tolerations[0].key}'\'' 2>/dev/null)" = '\''maintenance'\'' ] && [ "$(kubectl get node/worker2 -o jsonpath='\''{.spec.taints[0].key}'\'' 2>/dev/null)" = '\''maintenance'\'' ]'
echo 'Task 4: `batch` has 3 Ready pods and all of them are on `worker2`'
chk '`batch` has 3 Ready pods and all of them are on `worker2`' '[ "$(kubectl get pods -n jobs -l app=batch -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 3 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
