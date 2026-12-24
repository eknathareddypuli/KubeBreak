#!/usr/bin/env bash
# KubeBreak lab pack: Linux: answer questions from an access log (s281-linux-access-log)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: `five-hundreds.txt` holds the number 3'
chk '`five-hundreds.txt` holds the number 3' '[ -f "$HOME/five-hundreds.txt" ] && grep -Eq -- '\''^\s*3\s*$'\'' "$HOME/five-hundreds.txt"'
echo 'Task 2: `bad-clients.txt` holds exactly one address: 10.0.0.2'
chk '`bad-clients.txt` holds exactly one address: 10.0.0.2' '[ -f "$HOME/bad-clients.txt" ] && grep -Eq -- '\''^\s*10\.0\.0\.2\s*$'\'' "$HOME/bad-clients.txt"'
echo 'Constraint: Do not change the log.'
chk 'Do not change the log.' '[ -f '\''/var/log/access.log'\'' ] && grep -Eq -- '\''10\.0\.0\.5 GET /e 200'\'' '\''/var/log/access.log'\'''
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
