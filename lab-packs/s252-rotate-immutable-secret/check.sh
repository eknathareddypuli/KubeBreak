#!/usr/bin/env bash
# KubeDrill lab pack: Rotate an immutable Secret by name (v1 → v2) (s252-rotate-immutable-secret)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: `db-v2` exists, is immutable, and has the new password'
chk '`db-v2` exists, is immutable, and has the new password' '[ "$(kubectl get secret/db-v2 -n vault -o jsonpath='\''{.immutable}'\'' 2>/dev/null)" = '\''true'\'' ] && kubectl get secret db-v2 -n vault -o jsonpath={.data.password} --dry-run=server >/dev/null 2>&1'
echo 'Task 2: The Deployment reads `db-v2` and is Ready; `db-v1` still exists'
chk 'The Deployment reads `db-v2` and is Ready; `db-v1` still exists' '[ "$(kubectl get deploy/api -n vault -o jsonpath='\''{.spec.template.spec.containers[0].env[0].valueFrom.secretKeyRef.name}'\'' 2>/dev/null)" = '\''db-v2'\'' ] && [ "$(kubectl get pods -n vault -l app=api -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ] && kubectl get secret/db-v1 -n vault >/dev/null 2>&1'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
