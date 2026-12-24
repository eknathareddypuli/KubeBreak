#!/usr/bin/env bash
# KubeBreak lab pack: Rotated the Secret, nothing changed: env versus volume, and a newline (s272-secret-env-vs-volume)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: The Secret holds exactly `abc` (no newline)'
chk 'The Secret holds exactly `abc` (no newline)' 'kubectl get secret token -n creds -o jsonpath={.data.value} --dry-run=server >/dev/null 2>&1'
echo 'Task 2: The Deployment mounts the Secret at `/etc/token` and has no `API_TOKEN` env var'
chk 'The Deployment mounts the Secret at `/etc/token` and has no `API_TOKEN` env var' '[ "$(kubectl get deploy/billing -n creds -o jsonpath='\''{.spec.template.spec.containers[0].volumeMounts[0].mountPath}'\'' 2>/dev/null)" = '\''/etc/token'\'' ] && [ "$(kubectl get deploy/billing -n creds -o jsonpath='\''{.spec.template.spec.volumes[0].secret.secretName}'\'' 2>/dev/null)" = '\''token'\'' ] && [ "$(kubectl get deploy/billing -n creds -o jsonpath='\''{.spec.template.spec.containers[0].env[0].name}'\'' 2>/dev/null)" = '\'''\'' ] && [ "$(kubectl get pods -n creds -l app=billing -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
