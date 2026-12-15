#!/usr/bin/env bash
# KubeDrill lab pack: StatefulSet: one broken pod blocks the other two (s208-sts-parallel)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Find out why only `cache-0` exists'
chk 'Find out why only `cache-0` exists' 'kubectl get sts/cache -n sts-lab >/dev/null 2>&1'
echo 'Task 2: `cache` uses `podManagementPolicy: Parallel` and image `redis:7-alpine`'
chk '`cache` uses `podManagementPolicy: Parallel` and image `redis:7-alpine`' '[ "$(kubectl get sts/cache -n sts-lab -o jsonpath='\''{.spec.podManagementPolicy}'\'' 2>/dev/null)" = '\''Parallel'\'' ] && echo "$(kubectl get sts/cache -n sts-lab -o jsonpath='\''{.spec.template.spec.containers[0].image}'\'' 2>/dev/null)" | grep -Eq -- '\''^redis:7-alpine$'\'''
echo 'Task 3: Three pods Running and all three claims still exist'
chk 'Three pods Running and all three claims still exist' '[ "$(kubectl get pods -n sts-lab -l app=cache -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 3 ] && kubectl get pvc/data-cache-0 -n sts-lab >/dev/null 2>&1 && kubectl get pvc/data-cache-2 -n sts-lab >/dev/null 2>&1'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
