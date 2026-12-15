#!/usr/bin/env bash
# KubeDrill lab pack: Writes fail with "database space exceeded" (s181-etcd-nospace)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Read the current revision and the alarm'
chk 'Read the current revision and the alarm' 'true # (simulator-only check)'
echo 'Task 2: Defragment and clear the alarm'
chk 'Defragment and clear the alarm' 'true # (simulator-only check)'
echo 'Task 3: Create the ConfigMap `ok` in `etcd-lab`'
chk 'Create the ConfigMap `ok` in `etcd-lab`' 'kubectl get cm/ok -n etcd-lab >/dev/null 2>&1'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
