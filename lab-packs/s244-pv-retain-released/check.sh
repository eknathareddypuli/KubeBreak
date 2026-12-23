#!/usr/bin/env bash
# KubeBreak lab pack: Keep the data: Retain, Released and re-bind a PV (s244-pv-retain-released)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: The PV keeps its data when the claim goes (Retain)'
chk 'The PV keeps its data when the claim goes (Retain)' '[ "$(kubectl get pv/ledger-pv -o jsonpath='\''{.spec.persistentVolumeReclaimPolicy}'\'' 2>/dev/null)" = '\''Retain'\'' ] && [ "$(kubectl get PersistentVolume --no-headers 2>/dev/null | wc -l)" -ge 1 ] && [ "$(kubectl get PersistentVolume --no-headers 2>/dev/null | wc -l)" -le 1 ]'
echo 'Task 2: The old claim is gone and the volume is still there'
chk 'The old claim is gone and the volume is still there' '! kubectl get pvc/pgdata -n ledger >/dev/null 2>&1 && kubectl get pv/ledger-pv >/dev/null 2>&1'
echo 'Task 3: A new claim `pgdata-restored` is Bound to `ledger-pv`'
chk 'A new claim `pgdata-restored` is Bound to `ledger-pv`' '[ "$(kubectl get pvc/pgdata-restored -n ledger -o jsonpath='\''{.status.phase}'\'' 2>/dev/null)" = '\''Bound'\'' ] && [ "$(kubectl get pvc/pgdata-restored -n ledger -o jsonpath='\''{.spec.volumeName}'\'' 2>/dev/null)" = '\''ledger-pv'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
