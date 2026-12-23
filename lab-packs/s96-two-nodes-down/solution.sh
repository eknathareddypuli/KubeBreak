#!/usr/bin/env bash
# KubeBreak lab pack: Incident: two workers down at once (s96-two-nodes-down)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s96-two-nodes-down. Try the lab first.
ssh worker1 'journalctl -u kubelet'
ssh worker1 'sudo swapoff -a'
ssh worker1 'sudo systemctl restart kubelet'
ssh worker2 'df -h'
ssh worker2 'sudo journalctl --vacuum-size=200M'
kubectl get pods -n shop -o wide
