#!/usr/bin/env bash
# KubeBreak lab pack: Linux: find the log files and count the errors (s278-linux-find-logs)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s278-linux-find-logs. Try the lab first.
find /srv/app -name "*.log" > $HOME/logs.txt
cat /srv/app/logs/web.log /srv/app/logs/db/db.log | grep -c ERROR > $HOME/errors.txt
