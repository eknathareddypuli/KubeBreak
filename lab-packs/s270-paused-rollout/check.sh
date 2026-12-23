#!/usr/bin/env bash
# KubeBreak lab pack: The rollout nobody finished: paused, risky, no history (s270-paused-rollout)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Strategy is 25% unavailable and 25% surge'
chk 'Strategy is 25% unavailable and 25% surge' '[ "$(kubectl get deploy/shop -n rel2 -o jsonpath='\''{.spec.strategy.rollingUpdate.maxUnavailable}'\'' 2>/dev/null)" = '\''25%'\'' ] && [ "$(kubectl get deploy/shop -n rel2 -o jsonpath='\''{.spec.strategy.rollingUpdate.maxSurge}'\'' 2>/dev/null)" = '\''25%'\'' ]'
echo 'Task 2: 5 old revisions are kept'
chk '5 old revisions are kept' '[ "$(kubectl get deploy/shop -n rel2 -o jsonpath='\''{.spec.revisionHistoryLimit}'\'' 2>/dev/null)" = '\''5'\'' ]'
echo 'Task 3: The rollout is resumed and all 4 pods are Ready'
chk 'The rollout is resumed and all 4 pods are Ready' '[ "$(kubectl get deploy/shop -n rel2 -o jsonpath='\''{.spec.paused}'\'' 2>/dev/null)" = '\'''\'' ] && [ "$(kubectl get pods -n rel2 -l app=shop -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 4 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
