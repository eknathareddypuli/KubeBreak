#!/usr/bin/env bash
# KubeBreak lab pack: Linux: answer questions from an access log (s281-linux-access-log)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s281-linux-access-log. Try the lab first.
grep -c " 500$" /var/log/access.log > $HOME/five-hundreds.txt
grep " 500$" /var/log/access.log | cut -d" " -f1 | sort | uniq > $HOME/bad-clients.txt
