#!/usr/bin/env bash
# KubeBreak lab pack: Topology spread: three pods stay Pending with free nodes (s198-topology-spread)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Find out why the pods are Pending'
chk 'Find out why the pods are Pending' 'echo "$(kubectl get deploy/hog -n spread-lab -o jsonpath='\''{.spec.replicas}'\'' 2>/dev/null)" | grep -Eq -- '\''^1$'\'''
echo 'Task 2: All four `web` pods Running, spread constraint still present'
chk 'All four `web` pods Running, spread constraint still present' '[ "$(kubectl get pods -n spread-lab -l app=web -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 4 ] && echo "$(kubectl get deploy/web -n spread-lab -o jsonpath='\''{.spec.template.spec.topologySpreadConstraints[0].topologyKey}'\'' 2>/dev/null)" | grep -Eq -- '\''^topology\.kubernetes\.io/zone$'\'''
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
