#!/usr/bin/env bash
# KubeDrill lab pack: Run untrusted code in a sandbox: RuntimeClass (s124-runtimeclass)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Create RuntimeClass `gvisor` with handler `runsc`'
chk 'Create RuntimeClass `gvisor` with handler `runsc`' '[ "$(kubectl get runtimeclass/gvisor -o jsonpath='\''{.handler}'\'' 2>/dev/null)" = '\''runsc'\'' ]'
echo 'Task 2: `upload-scan` pods are Ready in the sandbox'
chk '`upload-scan` pods are Ready in the sandbox' '[ "$(kubectl get pods -n untrusted -l app=upload-scan -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ]'
echo 'Task 3: `thumbnailer` runs in the same sandbox'
chk '`thumbnailer` runs in the same sandbox' '[ "$(kubectl get deploy/thumbnailer -n untrusted -o jsonpath='\''{.spec.template.spec.runtimeClassName}'\'' 2>/dev/null)" = '\''gvisor'\'' ] && [ "$(kubectl get pods -n untrusted -l app=thumbnailer -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
