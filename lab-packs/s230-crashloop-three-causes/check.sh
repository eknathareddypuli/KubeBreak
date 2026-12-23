#!/usr/bin/env bash
# KubeBreak lab pack: Symptom set: three CrashLoopBackOff pods, three different causes (s230-crashloop-three-causes)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: `site` stops being restarted by its probe'
chk '`site` stops being restarted by its probe' '[ "$(kubectl get deploy/site -n triage-c -o jsonpath='\''{.spec.template.spec.containers[0].livenessProbe.httpGet.path}'\'' 2>/dev/null)" = '\''/'\'' ] && [ "$(kubectl get pods -n triage-c -l app=site -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo 'Task 2: `crunch` is no longer OOMKilled'
chk '`crunch` is no longer OOMKilled' '[ "$(kubectl get pods -n triage-c -l app=crunch -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo 'Task 3: `batcher` keeps running'
chk '`batcher` keeps running' '[ "$(kubectl get pods -n triage-c -l app=batcher -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
