#!/usr/bin/env bash
# KubeBreak lab pack: Downward API: pass the node name and pod IP to the container (s203-downward-api)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Create the pod with both fields'
chk 'Create the pod with both fields' '[ "$(kubectl get pod/agent -n down-lab -o jsonpath='\''{.spec.containers[0].env[0].valueFrom.fieldRef.fieldPath}'\'' 2>/dev/null)" = '\''spec.nodeName'\'' ] && [ "$(kubectl get pod/agent -n down-lab -o jsonpath='\''{.spec.containers[0].env[1].valueFrom.fieldRef.fieldPath}'\'' 2>/dev/null)" = '\''status.podIP'\'' ]'
echo 'Task 2: Save the value of `NODE_NAME` from inside the pod to `/root/node.txt`'
chk 'Save the value of `NODE_NAME` from inside the pod to `/root/node.txt`' '[ -f '\''/root/node.txt'\'' ] && grep -Eq -- '\''^worker[12]\s*$'\'' '\''/root/node.txt'\'' && [ "$(kubectl get pods -n down-lab -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
