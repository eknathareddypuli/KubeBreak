#!/usr/bin/env bash
# KubeDrill lab pack: Only images from the internal registry: a ValidatingAdmissionPolicy (s192-registry-policy)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Create the policy and its Deny binding'
chk 'Create the policy and its Deny binding' 'echo "$(kubectl get validatingadmissionpolicy/internal-registry-only -o jsonpath='\''{.spec.validations[0].expression}'\'' 2>/dev/null)" | grep -Eq -- '\''startsWith\(.registry\.example\.com/'\'' && echo "$(kubectl get validatingadmissionpolicybinding/internal-registry-only -o jsonpath='\''{.spec.validationActions}'\'' 2>/dev/null)" | grep -Eq -- '\''Deny'\'''
echo 'Task 2: A pod from the compliant registry is admitted'
chk 'A pod from the compliant registry is admitted' 'kubectl get pod/web-ok -n reg-lab >/dev/null 2>&1'
echo 'Task 3: A pod from Docker Hub is rejected (no pod `rogue` exists)'
chk 'A pod from Docker Hub is rejected (no pod `rogue` exists)' '! kubectl get pod/rogue -n reg-lab >/dev/null 2>&1 && echo "$(kubectl get validatingadmissionpolicybinding/internal-registry-only -o jsonpath='\''{.spec.policyName}'\'' 2>/dev/null)" | grep -Eq -- '\''^internal-registry-only$'\'''
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
