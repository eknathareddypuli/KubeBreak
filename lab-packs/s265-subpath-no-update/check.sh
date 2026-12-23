#!/usr/bin/env bash
# KubeBreak lab pack: The ConfigMap changed but the app still sees the old file (s265-subpath-no-update)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: The mount is the whole ConfigMap at `/etc/site` with no `subPath`'
chk 'The mount is the whole ConfigMap at `/etc/site` with no `subPath`' '[ "$(kubectl get deploy/web -n conf -o jsonpath='\''{.spec.template.spec.containers[0].volumeMounts[0].mountPath}'\'' 2>/dev/null)" = '\''/etc/site'\'' ] && [ "$(kubectl get deploy/web -n conf -o jsonpath='\''{.spec.template.spec.containers[0].volumeMounts[0].subPath}'\'' 2>/dev/null)" = '\'''\'' ] && [ "$(kubectl get pods -n conf -l app=web -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
