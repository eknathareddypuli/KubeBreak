#!/usr/bin/env bash
# KubeDrill lab pack: A password was committed in a ConfigMap (s197-secret-in-configmap)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: The password is gone from the ConfigMap'
chk 'The password is gone from the ConfigMap' 'echo "$(kubectl get configmap/app-config -n secret-lab -o jsonpath='\''{.data}'\'' 2>/dev/null)" | grep -Eq -- '\''^(?![\s\S]*hunter2)'\'' && echo "$(kubectl get configmap/app-config -n secret-lab -o jsonpath='\''{.data.DB_HOST}'\'' 2>/dev/null)" | grep -Eq -- '\''db'\'''
echo 'Task 2: A Secret `db-credentials` holds a NEW password'
chk 'A Secret `db-credentials` holds a NEW password' 'kubectl get secret/db-credentials -n secret-lab >/dev/null 2>&1 && echo "$(kubectl get secret/db-credentials -n secret-lab -o jsonpath='\''{.data.DB_PASSWORD}'\'' 2>/dev/null)" | grep -Eq -- '\''^(?!aHVudGVyMg==$).+'\'''
echo 'Task 3: `api` reads the password from the Secret and is Ready'
chk '`api` reads the password from the Secret and is Ready' '[ "$(kubectl get deploy/api -n secret-lab -o jsonpath='\''{.spec.template.spec.containers[0].env[0].valueFrom.secretKeyRef.name}'\'' 2>/dev/null)" = '\''db-credentials'\'' ] && [ "$(kubectl get pods -n secret-lab -l app=api -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo 'Constraint: Keep `LOG_LEVEL` and `DB_HOST` working from the ConfigMap.'
chk 'Keep `LOG_LEVEL` and `DB_HOST` working from the ConfigMap.' '[ "$(kubectl get configmap/app-config -n secret-lab -o jsonpath='\''{.data.LOG_LEVEL}'\'' 2>/dev/null)" = '\''info'\'' ] && [ "$(kubectl get configmap/app-config -n secret-lab -o jsonpath='\''{.data.DB_HOST}'\'' 2>/dev/null)" = '\''db.secret-lab.svc'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
