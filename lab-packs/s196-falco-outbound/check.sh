#!/usr/bin/env bash
# KubeBreak lab pack: Falco: alert on unexpected outbound connections from containers (s196-falco-outbound)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Condition: outbound, in a container, not to the cluster or loopback'
chk 'Condition: outbound, in a container, not to the cluster or loopback' '[ -f "$HOME/falco_outbound.yaml" ] && grep -Eq -- '\''^\s*condition:.*\boutbound\b'\'' "$HOME/falco_outbound.yaml" && [ -f "$HOME/falco_outbound.yaml" ] && grep -Eq -- '\''^\s*condition:.*\bcontainer\b'\'' "$HOME/falco_outbound.yaml" && [ -f "$HOME/falco_outbound.yaml" ] && grep -Eq -- '\''^\s*condition:.*\bnot\b.*(10\.0\.0\.0/8|127\.0\.0\.0/8|10\.|127\.)'\'' "$HOME/falco_outbound.yaml" && [ -f "$HOME/falco_outbound.yaml" ] && ! grep -Eq -- '\''evt\.type\s*=\s*connect\s*$'\'' "$HOME/falco_outbound.yaml"'
echo 'Task 2: Output names container, process and destination; priority NOTICE or higher'
chk 'Output names container, process and destination; priority NOTICE or higher' '[ -f "$HOME/falco_outbound.yaml" ] && grep -Eq -- '\''^\s*output:.*%container\.name'\'' "$HOME/falco_outbound.yaml" && [ -f "$HOME/falco_outbound.yaml" ] && grep -Eq -- '\''^\s*output:.*%proc\.name'\'' "$HOME/falco_outbound.yaml" && [ -f "$HOME/falco_outbound.yaml" ] && grep -Eq -- '\''^\s*output:.*%fd\.name'\'' "$HOME/falco_outbound.yaml" && [ -f "$HOME/falco_outbound.yaml" ] && grep -Eq -- '\''^\s*priority:\s*(NOTICE|WARNING|ERROR|CRITICAL|ALERT|EMERGENCY)\s*$'\'' "$HOME/falco_outbound.yaml"'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
