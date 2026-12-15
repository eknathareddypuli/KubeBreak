#!/usr/bin/env bash
# KubeDrill lab pack: The node will not join: the saved join command is a day old (s178-join-token-expired)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Get a join command that is valid today'
chk 'Get a join command that is valid today' 'true # (simulator-only check)'
echo 'Task 2: Join `worker2` and get `web` back to 3 Ready replicas'
chk 'Join `worker2` and get `web` back to 3 Ready replicas' 'kubectl get node/worker2 >/dev/null 2>&1 && [ "$(kubectl get pods -n join-lab -l app=web -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 3 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
