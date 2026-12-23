#!/usr/bin/env bash
# KubeBreak lab pack: Pods return after delete: find the owner and retire the workload (s276-orphan-owner)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: The Deployment and its pods are gone'
chk 'The Deployment and its pods are gone' '! kubectl get deploy/old-api -n retire >/dev/null 2>&1 && [ "$(kubectl get Pod -n retire --no-headers 2>/dev/null | wc -l)" -ge 0 ] && [ "$(kubectl get Pod -n retire --no-headers 2>/dev/null | wc -l)" -le 0 ]'
echo 'Task 2: Service `old-api` is still there'
chk 'Service `old-api` is still there' 'kubectl get svc/old-api -n retire >/dev/null 2>&1'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
