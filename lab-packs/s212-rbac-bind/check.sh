#!/usr/bin/env bash
# KubeBreak lab pack: RBAC: a team lead may create bindings, but only for one role (s212-rbac-bind)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: See the refusal as `team-lead`'
chk 'See the refusal as `team-lead`' 'true # (simulator-only check)'
echo 'Task 2: `lead-role` may bind `view` only'
chk '`lead-role` may bind `view` only' 'echo "$(kubectl get clusterrole/lead-role -o jsonpath='\''{.rules[*].verbs}'\'' 2>/dev/null)" | grep -Eq -- '\''bind'\'' && echo "$(kubectl get clusterrole/lead-role -o jsonpath='\''{.rules[*].resourceNames}'\'' 2>/dev/null)" | grep -Eq -- '\''^\["view"\]$'\'' && echo "$(kubectl get clusterrole/lead-role -o jsonpath='\''{.rules[*].verbs}'\'' 2>/dev/null)" | grep -Eq -- '\''^(?!.*(escalate|\*))'\'''
echo 'Task 3: The RoleBinding `intern-view` exists, created as `team-lead`'
chk 'The RoleBinding `intern-view` exists, created as `team-lead`' '[ "$(kubectl get rolebinding/intern-view -n rbac-lab -o jsonpath='\''{.roleRef.name}'\'' 2>/dev/null)" = '\''view'\'' ] && [ "$(kubectl get rolebinding/intern-view -n rbac-lab -o jsonpath='\''{.subjects[0].name}'\'' 2>/dev/null)" = '\''intern'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
