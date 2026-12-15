#!/usr/bin/env bash
# KubeDrill lab pack: StatefulSet canary: update only the last pod (s213-sts-canary)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Partition 3 and the new image in the StatefulSet'
chk 'Partition 3 and the new image in the StatefulSet' '[ "$(kubectl get sts/web -n canary-lab -o jsonpath='\''{.spec.updateStrategy.rollingUpdate.partition}'\'' 2>/dev/null)" = '\''3'\'' ] && [ "$(kubectl get sts/web -n canary-lab -o jsonpath='\''{.spec.template.spec.containers[0].image}'\'' 2>/dev/null)" = '\''nginx:1.27-alpine'\'' ]'
echo 'Task 2: Only `web-3` runs the new image'
chk 'Only `web-3` runs the new image' '[ "$(kubectl get pod/web-3 -n canary-lab -o jsonpath='\''{.spec.containers[0].image}'\'' 2>/dev/null)" = '\''nginx:1.27-alpine'\'' ] && [ "$(kubectl get pod/web-2 -n canary-lab -o jsonpath='\''{.spec.containers[0].image}'\'' 2>/dev/null)" = '\''nginx:1.25'\'' ]'
echo 'Task 3: The three older pods unchanged and everything Ready'
chk 'The three older pods unchanged and everything Ready' '[ "$(kubectl get pod/web-0 -n canary-lab -o jsonpath='\''{.spec.containers[0].image}'\'' 2>/dev/null)" = '\''nginx:1.25'\'' ] && [ "$(kubectl get pod/web-1 -n canary-lab -o jsonpath='\''{.spec.containers[0].image}'\'' 2>/dev/null)" = '\''nginx:1.25'\'' ] && [ "$(kubectl get pods -n canary-lab -l app=web -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 4 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
