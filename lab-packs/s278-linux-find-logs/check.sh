#!/usr/bin/env bash
# KubeBreak lab pack: Linux: find the log files and count the errors (s278-linux-find-logs)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: `/home/student/logs.txt` lists the two `.log` files and nothing else'
chk '`/home/student/logs.txt` lists the two `.log` files and nothing else' '[ -f "$HOME/logs.txt" ] && grep -Eq -- '\''^(?=[\s\S]*/srv/app/logs/web\.log\n)(?=[\s\S]*/srv/app/logs/db/db\.log\n)(?![\s\S]*web\.log\.1)(?![\s\S]*README)'\'' "$HOME/logs.txt"'
echo 'Task 2: `/home/student/errors.txt` holds the number of ERROR lines in those two files'
chk '`/home/student/errors.txt` holds the number of ERROR lines in those two files' '[ -f "$HOME/errors.txt" ] && grep -Eq -- '\''^\s*5\s*$'\'' "$HOME/errors.txt"'
echo 'Constraint: Do not change the log files.'
chk 'Do not change the log files.' '[ -f '\''/srv/app/logs/web.log'\'' ] && grep -Eq -- '\''ERROR timeout'\'' '\''/srv/app/logs/web.log'\'''
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
