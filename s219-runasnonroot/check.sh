#!/usr/bin/env bash
# KubeDrill lab pack: Pod refuses to start: runAsNonRoot with an image that runs as root (s219-runasnonroot)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Read the error'
chk 'Read the error' 'kubectl get deploy/web -n hardened >/dev/null 2>&1'
echo 'Task 2: Pod spec keeps `runAsNonRoot: true` and sets a numeric `runAsUser`'
chk 'Pod spec keeps `runAsNonRoot: true` and sets a numeric `runAsUser`' '[ "$(kubectl get deploy/web -n hardened -o jsonpath='\''{.spec.template.spec.securityContext.runAsNonRoot}'\'' 2>/dev/null)" = '\''true'\'' ] && echo "$(kubectl get deploy/web -n hardened -o jsonpath='\''{.spec.template.spec.securityContext.runAsUser}'\'' 2>/dev/null)" | grep -Eq -- '\''^[1-9][0-9]*$'\'''
echo 'Task 3: Container drops all capabilities and the pod is Ready'
chk 'Container drops all capabilities and the pod is Ready' 'echo "$(kubectl get deploy/web -n hardened -o jsonpath='\''{.spec.template.spec.containers[*].securityContext.capabilities.drop}'\'' 2>/dev/null)" | grep -Eq -- '\''ALL'\'' && [ "$(kubectl get pods -n hardened -l app=web -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
