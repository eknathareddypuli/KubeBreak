#!/usr/bin/env bash
# KubeDrill lab pack: Kubelet crash-loops after a reboot (s71-kubelet-swap)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s71-kubelet-swap. Try the lab first.
ssh worker1 'journalctl -u kubelet'
ssh worker1 'sudo swapoff -a'
ssh worker1 'sudo systemctl restart kubelet'
kubectl get nodes
