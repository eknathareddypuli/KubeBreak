#!/usr/bin/env bash
# KubeBreak lab pack: `kubectl explain` treasure hunt (s267-explain-hunt)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: `a1.txt` names the DNS policy field'
chk '`a1.txt` names the DNS policy field' '[ -f '\''/root/a1.txt'\'' ] && grep -Eq -- '\''^\s*dnsPolicy\s*$'\'' '\''/root/a1.txt'\'''
echo 'Task 2: `a2.txt` has the default history limit'
chk '`a2.txt` has the default history limit' '[ -f '\''/root/a2.txt'\'' ] && grep -Eq -- '\''^\s*10\s*$'\'' '\''/root/a2.txt'\'''
echo 'Task 3: `a3.txt` names the arguments field'
chk '`a3.txt` names the arguments field' '[ -f '\''/root/a3.txt'\'' ] && grep -Eq -- '\''^\s*args\s*$'\'' '\''/root/a3.txt'\'''
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
