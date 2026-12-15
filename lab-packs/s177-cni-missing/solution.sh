#!/usr/bin/env bash
# KubeDrill lab pack: Every new pod is stuck in ContainerCreating (s177-cni-missing)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s177-cni-missing. Try the lab first.
kubectl describe pods -n cni-lab
ls /etc/cni/net.d
mv /etc/cni/net.d/10-bridge.conflist.disabled /etc/cni/net.d/10-bridge.conflist
kubectl get pods -n cni-lab
