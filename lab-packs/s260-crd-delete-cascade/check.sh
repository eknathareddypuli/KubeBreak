#!/usr/bin/env bash
# KubeBreak lab pack: Remove a CRD without losing its data (s260-crd-delete-cascade)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: The backup file holds both Widgets'
chk 'The backup file holds both Widgets' '[ -f '\''/root/widgets-backup.yaml'\'' ] && grep -Eq -- '\''name: blue[\s\S]*name: green|name: green[\s\S]*name: blue'\'' '\''/root/widgets-backup.yaml'\'''
echo 'Task 2: The CRD is deleted'
chk 'The CRD is deleted' '! kubectl get crd/widgets.shop.example.io >/dev/null 2>&1'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
