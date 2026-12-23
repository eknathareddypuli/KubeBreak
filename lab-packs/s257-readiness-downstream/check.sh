#!/usr/bin/env bash
# KubeBreak lab pack: Every pod NotReady at once: the probe checks a dependency (s257-readiness-downstream)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Readiness probes `/`'
chk 'Readiness probes `/`' '[ "$(kubectl get deploy/gateway -n gate -o jsonpath='\''{.spec.template.spec.containers[0].readinessProbe.httpGet.path}'\'' 2>/dev/null)" = '\''/'\'' ]'
echo 'Task 2: Liveness probes `/`'
chk 'Liveness probes `/`' '[ "$(kubectl get deploy/gateway -n gate -o jsonpath='\''{.spec.template.spec.containers[0].livenessProbe.httpGet.path}'\'' 2>/dev/null)" = '\''/'\'' ]'
echo 'Task 3: All three pods are Ready'
chk 'All three pods are Ready' '[ "$(kubectl get pods -n gate -l app=gateway -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 3 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
