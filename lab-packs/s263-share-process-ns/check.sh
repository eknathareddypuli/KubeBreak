#!/usr/bin/env bash
# KubeBreak lab pack: Debug sidecar cannot see the app process (s263-share-process-ns)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: `shareProcessNamespace` is true and the pod is Ready'
chk '`shareProcessNamespace` is true and the pod is Ready' '[ "$(kubectl get deploy/web -n dbg -o jsonpath='\''{.spec.template.spec.shareProcessNamespace}'\'' 2>/dev/null)" = '\''true'\'' ] && [ "$(kubectl get pods -n dbg -l app=web -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
