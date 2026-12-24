#!/usr/bin/env bash
# KubeBreak lab pack: Policy engine: write a policy that blocks the latest tag (s283-policy-write)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: The file is a `ClusterPolicy` named `disallow-latest-tag` in Enforce mode'
chk 'The file is a `ClusterPolicy` named `disallow-latest-tag` in Enforce mode' '[ -f "$HOME/disallow-latest.yaml" ] && grep -Eq -- '\''kind:\s*ClusterPolicy'\'' "$HOME/disallow-latest.yaml" && [ -f "$HOME/disallow-latest.yaml" ] && grep -Eq -- '\''name:\s*disallow-latest-tag'\'' "$HOME/disallow-latest.yaml" && [ -f "$HOME/disallow-latest.yaml" ] && grep -Eq -- '\''validationFailureAction:\s*Enforce'\'' "$HOME/disallow-latest.yaml"'
echo 'Task 2: It matches Pods and rejects images that end in `:latest`'
chk 'It matches Pods and rejects images that end in `:latest`' '[ -f "$HOME/disallow-latest.yaml" ] && grep -Eq -- '\''kinds:\s*\[?\s*Pod'\'' "$HOME/disallow-latest.yaml" && [ -f "$HOME/disallow-latest.yaml" ] && grep -Eq -- '\''image:\s*"?!\*:latest'\'' "$HOME/disallow-latest.yaml"'
echo 'Constraint: Leave the example policy as it is.'
chk 'Leave the example policy as it is.' '[ -f "$HOME/policy/require-team-label.yaml" ] && grep -Eq -- '\''require-team-label'\'' "$HOME/policy/require-team-label.yaml"'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
