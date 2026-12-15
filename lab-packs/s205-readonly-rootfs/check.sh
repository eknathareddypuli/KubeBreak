#!/usr/bin/env bash
# KubeDrill lab pack: Read-only root filesystem: nginx crashes at start (s205-readonly-rootfs)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Save the crash log to `/root/rofs.log`'
chk 'Save the crash log to `/root/rofs.log`' '[ -f '\''/root/rofs.log'\'' ] && grep -Eq -- '\''Read-only file system'\'' '\''/root/rofs.log'\'''
echo 'Task 2: Pods run with a read-only root and two writable volumes'
chk 'Pods run with a read-only root and two writable volumes' '[ "$(kubectl get deploy/site -n rofs-lab -o jsonpath='\''{.spec.template.spec.containers[0].securityContext.readOnlyRootFilesystem}'\'' 2>/dev/null)" = '\''true'\'' ] && echo "$(kubectl get deploy/site -n rofs-lab -o jsonpath='\''{.spec.template.spec.volumes[1].name}'\'' 2>/dev/null)" | grep -Eq -- '\''^.+$'\'' && [ "$(kubectl get pods -n rofs-lab -l app=site -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
