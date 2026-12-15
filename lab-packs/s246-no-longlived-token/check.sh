#!/usr/bin/env bash
# KubeDrill lab pack: Replace a long-lived token Secret with a projected token (s246-no-longlived-token)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: The volume is a projected ServiceAccount token (path `token`, 3600 s)'
chk 'The volume is a projected ServiceAccount token (path `token`, 3600 s)' '[ "$(kubectl get deploy/deployer -n ci -o jsonpath='\''{.spec.template.spec.volumes[0].projected.sources[0].serviceAccountToken.path}'\'' 2>/dev/null)" = '\''token'\'' ] && [ "$(kubectl get deploy/deployer -n ci -o jsonpath='\''{.spec.template.spec.volumes[0].projected.sources[0].serviceAccountToken.expirationSeconds}'\'' 2>/dev/null)" = '\''3600'\'' ]'
echo 'Task 2: The pod is Ready and no token Secret exists'
chk 'The pod is Ready and no token Secret exists' '[ "$(kubectl get pods -n ci -l app=deployer -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ] && [ "$(kubectl get Secret -n ci --no-headers 2>/dev/null | wc -l)" -ge 0 ] && [ "$(kubectl get Secret -n ci --no-headers 2>/dev/null | wc -l)" -le 0 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
