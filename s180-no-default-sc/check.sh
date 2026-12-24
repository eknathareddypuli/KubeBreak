#!/usr/bin/env bash
# KubeBreak lab pack: A PVC without a class stays Pending: no default StorageClass (s180-no-default-sc)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Find which StorageClass is the default (and that none is)'
chk 'Find which StorageClass is the default (and that none is)' '[ "$(kubectl get sc/standard -o jsonpath='\''{.metadata.annotations.storageclass\.kubernetes\.io/is-default-class}'\'' 2>/dev/null)" = '\''true'\'' ]'
echo 'Task 2: `data` is Bound and `app` is Running'
chk '`data` is Bound and `app` is Running' '[ "$(kubectl get pods -n sc-lab -l app=app -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo 'Constraint: Do not delete either StorageClass.'
chk 'Do not delete either StorageClass.' 'kubectl get sc/standard >/dev/null 2>&1 && kubectl get sc/fast >/dev/null 2>&1'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
