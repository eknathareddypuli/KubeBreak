#!/usr/bin/env bash
# KubeBreak lab pack: Digest pinning: one image reference is malformed (s210-image-digest)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Find why the `api` pods do not start'
chk 'Find why the `api` pods do not start' 'kubectl get deploy/api -n supply-lab >/dev/null 2>&1'
echo 'Task 2: `api` pinned to the approved digest and Ready'
chk '`api` pinned to the approved digest and Ready' 'echo "$(kubectl get deploy/api -n supply-lab -o jsonpath='\''{.spec.template.spec.containers[0].image}'\'' 2>/dev/null)" | grep -Eq -- '\''^nginx@sha256:a1b2c3d4e5f60718a1b2c3d4e5f60718a1b2c3d4e5f60718a1b2c3d4e5f60718$'\'' && [ "$(kubectl get pods -n supply-lab -l app=api -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ]'
echo 'Task 3: `worker` pinned to its approved digest'
chk '`worker` pinned to its approved digest' 'echo "$(kubectl get deploy/worker -n supply-lab -o jsonpath='\''{.spec.template.spec.containers[0].image}'\'' 2>/dev/null)" | grep -Eq -- '\''^nginx@sha256:0f1e2d3c4b5a69780f1e2d3c4b5a69780f1e2d3c4b5a69780f1e2d3c4b5a6978$'\'' && [ "$(kubectl get pods -n supply-lab -l app=worker -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
