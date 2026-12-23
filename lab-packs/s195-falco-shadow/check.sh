#!/usr/bin/env bash
# KubeBreak lab pack: Falco: alert when a container reads /etc/shadow (s195-falco-shadow)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: The condition is a container read of the two shadow files only'
chk 'The condition is a container read of the two shadow files only' '[ -f "$HOME/falco_shadow.yaml" ] && grep -Eq -- '\''^\s*condition:.*open_read'\'' "$HOME/falco_shadow.yaml" && [ -f "$HOME/falco_shadow.yaml" ] && grep -Eq -- '\''^\s*condition:.*\bcontainer\b'\'' "$HOME/falco_shadow.yaml" && [ -f "$HOME/falco_shadow.yaml" ] && grep -Eq -- '\''^\s*condition:.*/etc/shadow'\'' "$HOME/falco_shadow.yaml" && [ -f "$HOME/falco_shadow.yaml" ] && ! grep -Eq -- '\''startswith\s+/etc\b'\'' "$HOME/falco_shadow.yaml"'
echo 'Task 2: The alert names container, process and user, at WARNING or higher'
chk 'The alert names container, process and user, at WARNING or higher' '[ -f "$HOME/falco_shadow.yaml" ] && grep -Eq -- '\''^\s*output:.*%container\.name'\'' "$HOME/falco_shadow.yaml" && [ -f "$HOME/falco_shadow.yaml" ] && grep -Eq -- '\''^\s*output:.*%proc\.name'\'' "$HOME/falco_shadow.yaml" && [ -f "$HOME/falco_shadow.yaml" ] && grep -Eq -- '\''^\s*output:.*%user\.name'\'' "$HOME/falco_shadow.yaml" && [ -f "$HOME/falco_shadow.yaml" ] && grep -Eq -- '\''^\s*priority:\s*(WARNING|ERROR|CRITICAL|ALERT|EMERGENCY)\s*$'\'' "$HOME/falco_shadow.yaml"'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
