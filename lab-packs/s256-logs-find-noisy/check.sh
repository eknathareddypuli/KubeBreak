#!/usr/bin/env bash
# KubeBreak lab pack: Four workers, one is flooding its log: find it and quiet it (s256-logs-find-noisy)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: `/root/noisy.txt` names the noisy Deployment'
chk '`/root/noisy.txt` names the noisy Deployment' '[ -f '\''/root/noisy.txt'\'' ] && grep -Eq -- '\''^\s*w3\s*$'\'' '\''/root/noisy.txt'\'''
echo 'Task 2: Only `w3` has `LOG_LEVEL=warn`'
chk 'Only `w3` has `LOG_LEVEL=warn`' '[ "$(kubectl get deploy/w3 -n fleet -o jsonpath='\''{.spec.template.spec.containers[0].env[0].value}'\'' 2>/dev/null)" = '\''warn'\'' ] && [ "$(kubectl get deploy/w1 -n fleet -o jsonpath='\''{.spec.template.spec.containers[0].env[0].name}'\'' 2>/dev/null)" = '\'''\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
