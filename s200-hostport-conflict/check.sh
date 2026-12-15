#!/usr/bin/env bash
# KubeDrill lab pack: hostPort: only two of four replicas can ever run (s200-hostport-conflict)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Find the scheduling message for the Pending pods'
chk 'Find the scheduling message for the Pending pods' '[ "$(kubectl get deploy/edge -n edge-lab -o jsonpath='\''{.spec.replicas}'\'' 2>/dev/null)" = '\''4'\'' ]'
echo 'Task 2: Four replicas Running without a `hostPort`'
chk 'Four replicas Running without a `hostPort`' 'echo "$(kubectl get deploy/edge -n edge-lab -o jsonpath='\''{.spec.template.spec.containers[0].ports}'\'' 2>/dev/null)" | grep -Eq -- '\''^(?![\s\S]*hostPort)'\'' && [ "$(kubectl get pods -n edge-lab -l app=edge -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 4 ]'
echo 'Task 3: Service `edge` is a NodePort on 30080'
chk 'Service `edge` is a NodePort on 30080' '[ "$(kubectl get svc/edge -n edge-lab -o jsonpath='\''{.spec.type}'\'' 2>/dev/null)" = '\''NodePort'\'' ] && [ "$(kubectl get svc/edge -n edge-lab -o jsonpath='\''{.spec.ports[0].nodePort}'\'' 2>/dev/null)" = '\''30080'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
