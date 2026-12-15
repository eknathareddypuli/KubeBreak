#!/usr/bin/env bash
# KubeDrill lab pack: New pods stay Pending and there are no events at all (s173-scheduler-down)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Work out why nothing is scheduling'
chk 'Work out why nothing is scheduling' '[ -f '\''/etc/kubernetes/manifests/kube-scheduler.yaml'\'' ] && grep -Eq -- '\''--bind-address=127\.0\.0\.1'\'' '\''/etc/kubernetes/manifests/kube-scheduler.yaml'\'''
echo 'Task 2: The scheduler is Running again'
chk 'The scheduler is Running again' '[ "$(kubectl get pods -n kube-system -l component=kube-scheduler -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 1 ]'
echo 'Task 3: Both `web` pods are scheduled and Ready'
chk 'Both `web` pods are scheduled and Ready' '[ "$(kubectl get pods -n sched-lab -l app=web -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
