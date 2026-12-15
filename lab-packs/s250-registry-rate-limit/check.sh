#!/usr/bin/env bash
# KubeDrill lab pack: Registry rate limit: three Deployments stuck on pulls (s250-registry-rate-limit)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Secret `hub-login` is a docker-registry Secret in `hub`'
chk 'Secret `hub-login` is a docker-registry Secret in `hub`' '[ "$(kubectl get secret/hub-login -n hub -o jsonpath='\''{.type}'\'' 2>/dev/null)" = '\''kubernetes.io/dockerconfigjson'\'' ]'
echo 'Task 2: The `default` ServiceAccount carries it'
chk 'The `default` ServiceAccount carries it' '[ "$(kubectl get sa/default -n hub -o jsonpath='\''{.imagePullSecrets[0].name}'\'' 2>/dev/null)" = '\''hub-login'\'' ]'
echo 'Task 3: All three Deployments are Ready'
chk 'All three Deployments are Ready' '[ "$(kubectl get pods -n hub -l app=api -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ] && [ "$(kubectl get pods -n hub -l app=web -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ] && [ "$(kubectl get pods -n hub -l app=jobs -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
