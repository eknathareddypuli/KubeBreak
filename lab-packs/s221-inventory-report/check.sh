#!/usr/bin/env bash
# KubeDrill lab pack: Inventory report: custom columns, sorted output and a jsonpath value (s221-inventory-report)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: `images.txt` has NAME and IMAGE columns'
chk '`images.txt` has NAME and IMAGE columns' '[ -f "$HOME/images.txt" ] && grep -Eq -- '\''NAME\s+IMAGE'\'' "$HOME/images.txt" && [ -f "$HOME/images.txt" ] && grep -Eq -- '\''api\s+nginx:1\.25'\'' "$HOME/images.txt" && [ -f "$HOME/images.txt" ] && grep -Eq -- '\''cache\s+redis:7'\'' "$HOME/images.txt"'
echo 'Task 2: `oldest.txt` lists pods oldest first'
chk '`oldest.txt` lists pods oldest first' '[ -f "$HOME/oldest.txt" ] && grep -Eq -- '\''pod/api'\'' "$HOME/oldest.txt" && [ -f "$HOME/oldest.txt" ] && grep -Eq -- '\''pod/worker'\'' "$HOME/oldest.txt" && [ -f "$HOME/oldest.txt" ] && grep -Eq -- '\''pod/cache'\'' "$HOME/oldest.txt" && [ -f "$HOME/oldest.txt" ] && grep -Eq -- '\''^pod/[a-z]+\npod/[a-z]+\npod/[a-z]+\s*$'\'' "$HOME/oldest.txt"'
echo 'Task 3: `node.txt` holds only the node of `api`'
chk '`node.txt` holds only the node of `api`' '[ -f "$HOME/node.txt" ] && grep -Eq -- '\''^(worker1|worker2)$'\'' "$HOME/node.txt"'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
