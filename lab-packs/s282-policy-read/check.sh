#!/usr/bin/env bash
# KubeBreak lab pack: Policy engine: which of these Pods would the policy block? (s282-policy-read)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: `blocked.txt` names exactly `pod-b` and `pod-c`'
chk '`blocked.txt` names exactly `pod-b` and `pod-c`' '[ -f "$HOME/blocked.txt" ] && grep -Eq -- '\''^(?=[\s\S]*pod-b)(?=[\s\S]*pod-c)(?![\s\S]*pod-a)'\'' "$HOME/blocked.txt"'
echo 'Constraint: Leave the policy and the manifests as they are.'
chk 'Leave the policy and the manifests as they are.' '[ -f "$HOME/policy/require-team-label.yaml" ] && grep -Eq -- '\''Enforce'\'' "$HOME/policy/require-team-label.yaml"'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
