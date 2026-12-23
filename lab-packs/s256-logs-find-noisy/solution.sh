#!/usr/bin/env bash
# KubeBreak lab pack: Four workers, one is flooding its log: find it and quiet it (s256-logs-find-noisy)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s256-logs-find-noisy. Try the lab first.
for d in w1 w2 w3 w4; do kubectl logs deploy/$d -n fleet --tail=1; done
echo w3 > /root/noisy.txt
kubectl set env deployment/w3 LOG_LEVEL=warn -n fleet
