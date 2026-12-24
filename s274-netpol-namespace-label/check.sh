#!/usr/bin/env bash
# KubeBreak lab pack: Works from one namespace, blocked from another: the label is missing (s274-netpol-namespace-label)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Namespace `web` carries `team=web`'
chk 'Namespace `web` carries `team=web`' 'kubectl get ns web --show-labels --dry-run=server >/dev/null 2>&1'
echo 'Task 2: The policy is unchanged'
chk 'The policy is unchanged' '[ "$(kubectl get netpol/from-web -n api2 -o jsonpath='\''{.spec.ingress[0].from[0].namespaceSelector.matchLabels.team}'\'' 2>/dev/null)" = '\''web'\'' ] && [ "$(kubectl get netpol/from-web -n api2 -o jsonpath='\''{.spec.ingress[0].from[1]}'\'' 2>/dev/null)" = '\'''\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
