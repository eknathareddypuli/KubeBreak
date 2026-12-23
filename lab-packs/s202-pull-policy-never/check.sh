#!/usr/bin/env bash
# KubeBreak lab pack: ErrImageNeverPull: the image is not on the node (s202-pull-policy-never)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Read the event that explains the status'
chk 'Read the event that explains the status' '[ "$(kubectl get deploy/reporter -n pull-lab -o jsonpath='\''{.spec.template.spec.containers[0].image}'\'' 2>/dev/null)" = '\''reporter:2.0'\'' ]'
echo 'Task 2: The pod runs with a policy that can pull'
chk 'The pod runs with a policy that can pull' 'echo "$(kubectl get deploy/reporter -n pull-lab -o jsonpath='\''{.spec.template.spec.containers[0].imagePullPolicy}'\'' 2>/dev/null)" | grep -Eq -- '\''^(IfNotPresent|Always)$'\'' && [ "$(kubectl get pods -n pull-lab -l app=reporter -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
