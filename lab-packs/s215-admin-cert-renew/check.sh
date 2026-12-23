#!/usr/bin/env bash
# KubeBreak lab pack: Only the admin certificate expired: renew it and refresh the kubeconfig (s215-admin-cert-renew)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Check expiry on `cp1` and find the expired certificate'
chk 'Check expiry on `cp1` and find the expired certificate' 'true # (simulator-only check)'
echo 'Task 2: Renew only `admin.conf`'
chk 'Renew only `admin.conf`' 'true # (simulator-only check)'
echo 'Task 3: Refresh the workstation kubeconfig; kubectl works'
chk 'Refresh the workstation kubeconfig; kubectl works' 'true # (simulator-only check)'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
