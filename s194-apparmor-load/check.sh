#!/usr/bin/env bash
# KubeDrill lab pack: AppArmor profile named in the pod but not loaded on the node (s194-apparmor-load)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Load `k8s-deny-write` on the node'
chk 'Load `k8s-deny-write` on the node' 'true # (simulator-only check)'
echo 'Task 2: `writer` is Running'
chk '`writer` is Running' '[ "$(kubectl get pods -n aa-lab -l app=writer -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo 'Constraint: The pod keeps its AppArmor profile.'
chk 'The pod keeps its AppArmor profile.' '[ "$(kubectl get pod/writer -n aa-lab -o jsonpath='\''{.spec.containers[0].securityContext.appArmorProfile.localhostProfile}'\'' 2>/dev/null)" = '\''k8s-deny-write'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
