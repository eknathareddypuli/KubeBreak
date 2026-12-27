#!/usr/bin/env bash
# KubeBreak lab pack: Chain: the CI account is forbidden to deploy (s287-chain-ci-forbidden)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: `ci-bot` can create deployments in `apps`'
chk '`ci-bot` can create deployments in `apps`' '[ "$(kubectl auth can-i create deployments --as=system:serviceaccount:ci:ci-bot -n apps 2>/dev/null)" = yes ]'
echo 'Task 2: The broken binding in `ci` is gone'
chk 'The broken binding in `ci` is gone' '! kubectl get rolebinding/deployer-binding -n ci >/dev/null 2>&1'
echo 'Constraint: No ClusterRole and no wildcard: `ci-bot` must not be able to delete deployments or read secrets.'
chk 'No ClusterRole and no wildcard: `ci-bot` must not be able to delete deployments or read secrets.' '[ "$(kubectl auth can-i delete deployments --as=system:serviceaccount:ci:ci-bot -n apps 2>/dev/null)" = no ] && [ "$(kubectl auth can-i get secrets --as=system:serviceaccount:ci:ci-bot -n apps 2>/dev/null)" = no ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
