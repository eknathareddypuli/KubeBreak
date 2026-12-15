#!/usr/bin/env bash
# KubeDrill lab pack: Node auto-updates and a network setting: stage the rollout (s249-node-autoupdate-plan)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Automatic upgrades are off in `20auto-upgrades`'
chk 'Automatic upgrades are off in `20auto-upgrades`' '[ -f "$HOME/node-config/20auto-upgrades" ] && grep -q -F -- '\''Unattended-Upgrade "0"'\'' "$HOME/node-config/20auto-upgrades"'
echo 'Task 2: `networkd.conf` sets `ManageForeignRoutes=no`'
chk '`networkd.conf` sets `ManageForeignRoutes=no`' '[ -f "$HOME/node-config/networkd.conf" ] && grep -q -F -- '\''ManageForeignRoutes=no'\'' "$HOME/node-config/networkd.conf" && [ -f "$HOME/node-config/networkd.conf" ] && grep -q -F -- '\''[Network]'\'' "$HOME/node-config/networkd.conf"'
echo 'Task 3: `worker1` is wave 1 and `worker2` is wave 2'
chk '`worker1` is wave 1 and `worker2` is wave 2' 'kubectl get nodes -l upgrade-wave=1 -o name --dry-run=server >/dev/null 2>&1 && kubectl get nodes -l upgrade-wave=2 -o name --dry-run=server >/dev/null 2>&1'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
