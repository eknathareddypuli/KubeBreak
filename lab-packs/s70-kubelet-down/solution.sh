#!/usr/bin/env bash
# KubeDrill lab pack: Node NotReady: kubelet stopped (s70-kubelet-down)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s70-kubelet-down. Try the lab first.
kubectl get nodes
kubectl describe node worker2
ssh worker2 'sudo systemctl status kubelet'
ssh worker2 'sudo systemctl start kubelet'
kubectl get nodes
