#!/usr/bin/env bash
# KubeBreak lab pack: Two init containers in the wrong order (s261-init-order)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: `make-config` is the first init container'
chk '`make-config` is the first init container' '[ "$(kubectl get deploy/app -n boot -o jsonpath='\''{.spec.template.spec.initContainers[0].name}'\'' 2>/dev/null)" = '\''make-config'\'' ]'
echo 'Task 2: Both init containers still mount `work`'
chk 'Both init containers still mount `work`' '[ "$(kubectl get deploy/app -n boot -o jsonpath='\''{.spec.template.spec.initContainers[1].volumeMounts[0].name}'\'' 2>/dev/null)" = '\''work'\'' ] && [ "$(kubectl get deploy/app -n boot -o jsonpath='\''{.spec.template.spec.initContainers[0].volumeMounts[0].name}'\'' 2>/dev/null)" = '\''work'\'' ] && [ "$(kubectl get pods -n boot -l app=app -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
