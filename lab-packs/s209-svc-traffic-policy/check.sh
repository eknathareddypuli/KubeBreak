#!/usr/bin/env bash
# KubeBreak lab pack: Service: keep client IPs and sticky sessions (s209-svc-traffic-policy)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Read why the manifest is refused'
chk 'Read why the manifest is refused' 'kubectl get svc/api -n edge-svc >/dev/null 2>&1'
echo 'Task 2: `api` is a NodePort on 30090'
chk '`api` is a NodePort on 30090' '[ "$(kubectl get svc/api -n edge-svc -o jsonpath='\''{.spec.type}'\'' 2>/dev/null)" = '\''NodePort'\'' ] && [ "$(kubectl get svc/api -n edge-svc -o jsonpath='\''{.spec.ports[0].nodePort}'\'' 2>/dev/null)" = '\''30090'\'' ]'
echo 'Task 3: Client IP preserved and one-hour sticky sessions'
chk 'Client IP preserved and one-hour sticky sessions' '[ "$(kubectl get svc/api -n edge-svc -o jsonpath='\''{.spec.externalTrafficPolicy}'\'' 2>/dev/null)" = '\''Local'\'' ] && [ "$(kubectl get svc/api -n edge-svc -o jsonpath='\''{.spec.sessionAffinity}'\'' 2>/dev/null)" = '\''ClientIP'\'' ] && [ "$(kubectl get svc/api -n edge-svc -o jsonpath='\''{.spec.sessionAffinityConfig.clientIP.timeoutSeconds}'\'' 2>/dev/null)" = '\''3600'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
