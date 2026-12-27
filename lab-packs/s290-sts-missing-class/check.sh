#!/usr/bin/env bash
# KubeBreak lab pack: Storage: StatefulSet claims name a class that does not exist (s290-sts-missing-class)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: A StorageClass named `fast` exists'
chk 'A StorageClass named `fast` exists' 'kubectl get sc/fast >/dev/null 2>&1'
echo 'Task 2: `kv-0` is Ready and its claim is Bound'
chk '`kv-0` is Ready and its claim is Bound' '[ "$(kubectl get pods -n db -l app=kv -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ] && [ "$(kubectl get pvc/data-kv-0 -n db -o jsonpath='\''{.status.phase}'\'' 2>/dev/null)" = '\''Bound'\'' ]'
echo 'Constraint: Leave the StatefulSet'\''s template as it is (it is immutable anyway).'
chk 'Leave the StatefulSet'\''s template as it is (it is immutable anyway).' '[ "$(kubectl get sts/kv -n db -o jsonpath='\''{.spec.volumeClaimTemplates[0].spec.storageClassName}'\'' 2>/dev/null)" = '\''fast'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
