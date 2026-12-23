#!/usr/bin/env bash
# KubeBreak lab pack: Audit policy: the first matching rule wins (s222-audit-rule-order)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Read the draft and find the rule that hides the others'
chk 'Read the draft and find the rule that hides the others' '[ -f "$HOME/audit-policy.yaml" ]'
echo 'Task 2: The catch-all `Metadata` rule is last'
chk 'The catch-all `Metadata` rule is last' '[ -f "$HOME/audit-policy.yaml" ] && grep -Eq -- '\''resources: \["secrets"\][\s\S]*- level: Metadata\s*$'\'' "$HOME/audit-policy.yaml"'
echo 'Task 3: All four rules are still present, Secrets are not logged above Metadata'
chk 'All four rules are still present, Secrets are not logged above Metadata' '[ -f "$HOME/audit-policy.yaml" ] && grep -Eq -- '\''level: None'\'' "$HOME/audit-policy.yaml" && [ -f "$HOME/audit-policy.yaml" ] && grep -Eq -- '\''level: RequestResponse[\s\S]*pods/exec'\'' "$HOME/audit-policy.yaml" && [ -f "$HOME/audit-policy.yaml" ] && ! grep -Eq -- '\''level: (Request|RequestResponse)\s*\n\s*resources:\s*\n\s*- group: ""\s*\n\s*resources: \["secrets"\]'\'' "$HOME/audit-policy.yaml"'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
