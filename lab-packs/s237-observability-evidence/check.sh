#!/usr/bin/env bash
# KubeDrill lab pack: Observability: read the sidecar, keep the evidence, then fix the probes (s237-observability-evidence)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: `/root/audit.log` holds the `audit` container'\''s log'
chk '`/root/audit.log` holds the `audit` container'\''s log' '[ -f '\''/root/audit.log'\'' ] && grep -Eq -- '\''GET /ready 404'\'' '\''/root/audit.log'\'''
echo 'Task 2: `/root/warn.txt` holds the Warning events of `obs`'
chk '`/root/warn.txt` holds the Warning events of `obs`' '[ -f '\''/root/warn.txt'\'' ] && grep -Eq -- '\''Warning'\'' '\''/root/warn.txt'\'''
echo 'Task 3: The readiness probe checks a path that answers'
chk 'The readiness probe checks a path that answers' '[ "$(kubectl get deploy/orders -n obs -o jsonpath='\''{.spec.template.spec.containers[0].readinessProbe.httpGet.path}'\'' 2>/dev/null)" = '\''/'\'' ] && [ "$(kubectl get pods -n obs -l app=orders -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ]'
echo 'Task 4: A liveness probe on `/`, every 10 seconds, 3 failures tolerated'
chk 'A liveness probe on `/`, every 10 seconds, 3 failures tolerated' '[ "$(kubectl get deploy/orders -n obs -o jsonpath='\''{.spec.template.spec.containers[0].livenessProbe.httpGet.path}'\'' 2>/dev/null)" = '\''/'\'' ] && [ "$(kubectl get deploy/orders -n obs -o jsonpath='\''{.spec.template.spec.containers[0].livenessProbe.periodSeconds}'\'' 2>/dev/null)" = '\''10'\'' ] && [ "$(kubectl get deploy/orders -n obs -o jsonpath='\''{.spec.template.spec.containers[0].livenessProbe.failureThreshold}'\'' 2>/dev/null)" = '\''3'\'' ] && kubectl get deploy/orders -n obs >/dev/null 2>&1 && [ "$(kubectl get deploy/orders -n obs -o jsonpath='\''{.spec.template.spec.containers[0].readinessProbe.httpGet.path}'\'' 2>/dev/null)" = '\''/'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
