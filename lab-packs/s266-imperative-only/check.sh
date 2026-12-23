#!/usr/bin/env bash
# KubeBreak lab pack: Speed run: five objects, no YAML file (s266-imperative-only)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Deployment `web` has 3 Ready replicas and Service `web` exposes port 80'
chk 'Deployment `web` has 3 Ready replicas and Service `web` exposes port 80' '[ "$(kubectl get pods -n speed -l app=web -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 3 ] && [ "$(kubectl get svc/web -n speed -o jsonpath='\''{.spec.ports[0].port}'\'' 2>/dev/null)" = '\''80'\'' ]'
echo 'Task 2: Job `once` and CronJob `tick` exist with the right schedule'
chk 'Job `once` and CronJob `tick` exist with the right schedule' 'kubectl get job/once -n speed >/dev/null 2>&1 && [ "$(kubectl get cronjob/tick -n speed -o jsonpath='\''{.spec.schedule}'\'' 2>/dev/null)" = '\''*/10 * * * *'\'' ]'
echo 'Task 3: ConfigMap `cfg` holds `a=1`'
chk 'ConfigMap `cfg` holds `a=1`' '[ "$(kubectl get cm/cfg -n speed -o jsonpath='\''{.data.a}'\'' 2>/dev/null)" = '\''1'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
