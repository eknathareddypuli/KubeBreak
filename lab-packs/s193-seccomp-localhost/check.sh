#!/usr/bin/env bash
# KubeDrill lab pack: A pod with a Localhost seccomp profile will not start (s193-seccomp-localhost)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Install the profile under the kubelet seccomp directory'
chk 'Install the profile under the kubelet seccomp directory' '[ -f '\''/var/lib/kubelet/seccomp/profiles/block-chmod.json'\'' ] && grep -Eq -- '\''SCMP_ACT_ERRNO'\'' '\''/var/lib/kubelet/seccomp/profiles/block-chmod.json'\'''
echo 'Task 2: `locked` is Running'
chk '`locked` is Running' '[ "$(kubectl get pods -n sec-lab -l app=locked -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo 'Constraint: The pod keeps its Localhost seccomp profile.'
chk 'The pod keeps its Localhost seccomp profile.' '[ "$(kubectl get pod/locked -n sec-lab -o jsonpath='\''{.spec.securityContext.seccompProfile.type}'\'' 2>/dev/null)" = '\''Localhost'\'' ] && [ "$(kubectl get pod/locked -n sec-lab -o jsonpath='\''{.spec.securityContext.seccompProfile.localhostProfile}'\'' 2>/dev/null)" = '\''profiles/block-chmod.json'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
