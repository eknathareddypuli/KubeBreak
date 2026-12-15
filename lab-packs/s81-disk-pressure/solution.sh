#!/usr/bin/env bash
# KubeDrill lab pack: Node under disk pressure: pods being evicted (s81-disk-pressure)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s81-disk-pressure. Try the lab first.
kubectl describe node worker1
ssh worker1 'df -h'
ssh worker1 'du -sh /var/log/*'
ssh worker1 'sudo journalctl --vacuum-size=200M'
kubectl get pods -n shop
