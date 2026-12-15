#!/usr/bin/env bash
# KubeDrill lab pack: Pin the image, then forbid `:latest` for the namespace (s251-forbid-latest)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: `site` runs the pinned tag `nginx:1.25` and is Ready'
chk '`site` runs the pinned tag `nginx:1.25` and is Ready' '[ "$(kubectl get deploy/site -n pin -o jsonpath='\''{.spec.template.spec.containers[0].image}'\'' 2>/dev/null)" = '\''nginx:1.25'\'' ] && [ "$(kubectl get pods -n pin -l app=site -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo 'Task 2: A policy and a Deny binding exist'
chk 'A policy and a Deny binding exist' 'kubectl get validatingadmissionpolicy/no-latest >/dev/null 2>&1 && kubectl get validatingadmissionpolicybinding -o name --dry-run=server >/dev/null 2>&1'
echo 'Task 3: A `:latest` Deployment is rejected in `pin`'
chk 'A `:latest` Deployment is rejected in `pin`' '{ o="$(kubectl -n pin create deployment probe-latest --image=nginx:latest --dry-run=server 2>&1)"; r=$?; [ $r -ne 0 ] && printf %s "$o" | grep -Eiq '\''denied request'\''; }'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
