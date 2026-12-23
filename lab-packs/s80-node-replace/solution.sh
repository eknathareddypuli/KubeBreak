#!/usr/bin/env bash
# KubeBreak lab pack: Replace a dead node (drain, delete, reset, rejoin) (s80-node-replace)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s80-node-replace. Try the lab first.
kubectl drain worker2 --ignore-daemonsets --delete-emptydir-data --force
kubectl delete node worker2
ssh worker2 'sudo kubeadm reset -f'
ssh cp1 'sudo kubeadm token create --print-join-command'
ssh worker2 'sudo kubeadm join 192.168.49.2:6443 --token abcdef.0123456789abcdef --discovery-token-ca-cert-hash sha256:7f1c0a5f9e1c3b9d2a4e6f8081726354a9b8c7d6e5f4031221b0a99887766554'
kubectl get nodes
