#!/usr/bin/env bash
# KubeBreak lab pack: DNS: every external lookup tries five search domains first (s211-ndots-dnsconfig)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Read the resolver settings of a `fetcher` pod'
chk 'Read the resolver settings of a `fetcher` pod' 'kubectl get deploy/fetcher -n dns-lab >/dev/null 2>&1'
echo 'Task 2: `fetcher` pods use `ndots:1` through `dnsConfig`'
chk '`fetcher` pods use `ndots:1` through `dnsConfig`' 'echo "$(kubectl get deploy/fetcher -n dns-lab -o jsonpath='\''{.spec.template.spec.dnsConfig.options[*].value}'\'' 2>/dev/null)" | grep -Eq -- '\''^1$'\'' && [ "$(kubectl get pods -n dns-lab -l app=fetcher -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ]'
echo 'Task 3: Cluster DNS still in use'
chk 'Cluster DNS still in use' '[ "$(kubectl get deploy/fetcher -n dns-lab -o jsonpath='\''{.spec.template.spec.dnsPolicy}'\'' 2>/dev/null)" = '\''ClusterFirst'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
