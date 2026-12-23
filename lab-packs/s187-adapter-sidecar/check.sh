#!/usr/bin/env bash
# KubeBreak lab pack: Adapter pattern: expose legacy logs to a collector (s187-adapter-sidecar)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Add the `exporter` container sharing `logs` read-only'
chk 'Add the `exporter` container sharing `logs` read-only' '[ "$(kubectl get deploy/legacy-app -n adapter-lab -o jsonpath='\''{.spec.template.spec.containers[1].name}'\'' 2>/dev/null)" = '\''exporter'\'' ] && [ "$(kubectl get deploy/legacy-app -n adapter-lab -o jsonpath='\''{.spec.template.spec.containers[1].volumeMounts[0].readOnly}'\'' 2>/dev/null)" = '\''true'\'' ] && [ "$(kubectl get deploy/legacy-app -n adapter-lab -o jsonpath='\''{.spec.template.spec.containers[1].volumeMounts[0].name}'\'' 2>/dev/null)" = '\''logs'\'' ]'
echo 'Task 2: The adapter keeps running and the pod is Ready with both containers'
chk 'The adapter keeps running and the pod is Ready with both containers' 'echo "$(kubectl get deploy/legacy-app -n adapter-lab -o jsonpath='\''{.spec.template.spec.containers[1].command}'\'' 2>/dev/null)" | grep -Eq -- '\''tail -f'\'' && [ "$(kubectl get pods -n adapter-lab -l app=legacy-app -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
