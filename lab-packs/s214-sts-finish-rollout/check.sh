#!/usr/bin/env bash
# KubeBreak lab pack: StatefulSet rollout "complete" but three pods are still on the old image (s214-sts-finish-rollout)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Read the rollout state'
chk 'Read the rollout state' 'kubectl get sts/queue -n queue-lab >/dev/null 2>&1'
echo 'Task 2: Partition lowered to 0'
chk 'Partition lowered to 0' '[ "$(kubectl get sts/queue -n queue-lab -o jsonpath='\''{.spec.updateStrategy.rollingUpdate.partition}'\'' 2>/dev/null)" = '\''0'\'' ]'
echo 'Task 3: All five pods on `nginx:1.27-alpine` and Ready'
chk 'All five pods on `nginx:1.27-alpine` and Ready' '[ "$(kubectl get pod/queue-0 -n queue-lab -o jsonpath='\''{.spec.containers[0].image}'\'' 2>/dev/null)" = '\''nginx:1.27-alpine'\'' ] && [ "$(kubectl get pod/queue-2 -n queue-lab -o jsonpath='\''{.spec.containers[0].image}'\'' 2>/dev/null)" = '\''nginx:1.27-alpine'\'' ] && [ "$(kubectl get sts/queue -n queue-lab -o jsonpath='\''{.status.updatedReplicas}'\'' 2>/dev/null)" = '\''5'\'' ] && [ "$(kubectl get pods -n queue-lab -l app=queue -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 5 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
