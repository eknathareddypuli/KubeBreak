#!/usr/bin/env bash
# KubeDrill lab pack: Game day: three independent faults in one namespace (s216-gameday-three)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: `web` pods Ready'
chk '`web` pods Ready' '[ "$(kubectl get pods -n gameday -l app=web -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ]'
echo 'Task 2: `tester` reaches `api:80`'
chk '`tester` reaches `api:80`' 'kubectl exec -n gameday tester -- wget -qO- -T 3 api:80 >/dev/null 2>&1'
echo 'Task 3: `worker` pods Ready'
chk '`worker` pods Ready' '[ "$(kubectl get pods -n gameday -l app=worker -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ] && [ "$(kubectl get cm/worker-config -n gameday -o jsonpath='\''{.data.Mode}'\'' 2>/dev/null)" = '\''batch'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
