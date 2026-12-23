#!/usr/bin/env bash
# KubeBreak lab pack: NetworkPolicy: two selectors in one peer, not two peers (s217-netpol-and-or)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Read the policy and test from the three pods'
chk 'Read the policy and test from the three pods' 'kubectl get networkpolicy/store-in -n vault >/dev/null 2>&1'
echo 'Task 2: `backup` in `ops` still reaches the store'
chk '`backup` in `ops` still reaches the store' 'kubectl exec -n ops backup -- wget -qO- -T 3 store.vault:80 >/dev/null 2>&1'
echo 'Task 3: `scratch` in `ops` is refused'
chk '`scratch` in `ops` is refused' '! kubectl exec -n ops scratch -- wget -qO- -T 3 store.vault:80 >/dev/null 2>&1'
echo 'Task 4: `rogue` in `vault` is refused'
chk '`rogue` in `vault` is refused' '! kubectl exec -n vault rogue -- wget -qO- -T 3 store.vault:80 >/dev/null 2>&1'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
