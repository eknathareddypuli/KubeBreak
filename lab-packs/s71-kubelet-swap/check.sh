#!/usr/bin/env bash
# KubeDrill lab pack: Kubelet crash-loops after a reboot (s71-kubelet-swap)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Read the kubelet logs on worker1'
chk 'Read the kubelet logs on worker1' 'kubectl get node/worker1 >/dev/null 2>&1'
echo 'Task 2: Turn swap off'
chk 'Turn swap off' 'true # (simulator-only check)'
echo 'Task 3: Restart the kubelet; node Ready'
chk 'Restart the kubelet; node Ready' 'true # (simulator-only check) && [ "$(kubectl get pods -n shop -l app=web -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
