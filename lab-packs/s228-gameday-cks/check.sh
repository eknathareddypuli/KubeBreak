#!/usr/bin/env bash
# KubeBreak lab pack: Game day (CKS): four hardening gaps in one namespace (s228-gameday-cks)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: `books` pod Ready under `restricted`'
chk '`books` pod Ready under `restricted`' '[ "$(kubectl get pods -n ledger -l app=books -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ] && [ "$(kubectl get ns/ledger -o jsonpath='\''{.metadata.labels.pod-security\.kubernetes\.io/enforce}'\'' 2>/dev/null)" = '\''restricted'\'' ]'
echo 'Task 2: ServiceAccount `default` has no admin rights in `ledger`'
chk 'ServiceAccount `default` has no admin rights in `ledger`' '[ "$(kubectl auth can-i create deployments --as=system:serviceaccount:ledger:default -n ledger 2>/dev/null)" = no ]'
echo 'Task 3: NetworkPolicy `default-deny` denies all ingress'
chk 'NetworkPolicy `default-deny` denies all ingress' '[ "$(kubectl get netpol/default-deny -n ledger -o jsonpath='\''{.spec.policyTypes[0]}'\'' 2>/dev/null)" = '\''Ingress'\'' ] && [ "$(kubectl get netpol/default-deny -n ledger -o jsonpath='\''{.spec.podSelector}'\'' 2>/dev/null)" = '\''{}'\'' ]'
echo 'Task 4: `audit-job` uses an exact tag and is Ready'
chk '`audit-job` uses an exact tag and is Ready' '[ "$(kubectl get deploy/audit-job -n ledger -o jsonpath='\''{.spec.template.spec.containers[0].image}'\'' 2>/dev/null)" = '\''nginx:1.25'\'' ] && [ "$(kubectl get pods -n ledger -l app=audit-job -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
