#!/usr/bin/env bash
# KubeBreak lab pack: Restore etcd from the right snapshot (s115-etcd-restore)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Restore the snapshot taken BEFORE the deletion into `/var/lib/etcd-restore`'
chk 'Restore the snapshot taken BEFORE the deletion into `/var/lib/etcd-restore`' '[ -f '\''/var/lib/etcd-restore/member/snap/db'\'' ] && grep -Eq -- '\''"rev":4121'\'' '\''/var/lib/etcd-restore/member/snap/db'\'''
echo 'Task 2: Point the etcd static pod at the restored directory'
chk 'Point the etcd static pod at the restored directory' '[ -f '\''/etc/kubernetes/manifests/etcd.yaml'\'' ] && grep -q -F -- '\''path: /var/lib/etcd-restore'\'' '\''/etc/kubernetes/manifests/etcd.yaml'\'''
echo 'Task 3: Confirm `orders` is back with its `checkout` Deployment'
chk 'Confirm `orders` is back with its `checkout` Deployment' '[ "$(kubectl get pods -n orders -l app=checkout -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
