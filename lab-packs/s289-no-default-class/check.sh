#!/usr/bin/env bash
# KubeBreak lab pack: Storage: a claim with no class and no default (s289-no-default-class)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: `standard` is the default StorageClass'
chk '`standard` is the default StorageClass' '[ "$(kubectl get sc/standard -o jsonpath='\''{.metadata.annotations.storageclass\.kubernetes\.io/is-default-class}'\'' 2>/dev/null)" = '\''true'\'' ]'
echo 'Task 2: The claim is Bound and the Pod is Running'
chk 'The claim is Bound and the Pod is Running' '[ "$(kubectl get pvc/cache-data -n cache -o jsonpath='\''{.status.phase}'\'' 2>/dev/null)" = '\''Bound'\'' ] && [ "$(kubectl get pods -n cache -l app=cache -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo 'Constraint: Keep the same claim (do not delete and recreate it).'
chk 'Keep the same claim (do not delete and recreate it).' '[ "$(kubectl get pvc/cache-data -n cache -o jsonpath='\''{.metadata.annotations.kubebreak/original}'\'' 2>/dev/null)" = '\''yes'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
