#!/usr/bin/env bash
# KubeDrill lab pack: apply fails: the Deployment selector is immutable (s206-immutable-selector)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Read the refusal'
chk 'Read the refusal' 'kubectl get svc/api -n sel-lab >/dev/null 2>&1'
echo 'Task 2: `api` selects on `app` and `tier`, with 2 Ready pods'
chk '`api` selects on `app` and `tier`, with 2 Ready pods' '[ "$(kubectl get deploy/api -n sel-lab -o jsonpath='\''{.spec.selector.matchLabels.tier}'\'' 2>/dev/null)" = '\''backend'\'' ] && [ "$(kubectl get pods -n sel-lab -l app=api,tier=backend -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ]'
echo 'Task 3: The Service `api` still has endpoints'
chk 'The Service `api` still has endpoints' '[ "$(kubectl get endpoints api -n sel-lab -o jsonpath='\''{.subsets[*].addresses[*].ip}'\'' 2>/dev/null | wc -w)" -ge 2 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
