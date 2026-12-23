#!/usr/bin/env bash
# KubeBreak lab pack: The node will not join: the saved join command is a day old (s178-join-token-expired)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s178-join-token-expired. Try the lab first.
cat /root/join.txt
ssh cp1 'sudo kubeadm token create --print-join-command'
ssh worker2 'sudo kubeadm join 192.168.49.2:6443 --token d7k2xp.9f4s1d6h3q0w5z2c --discovery-token-ca-cert-hash sha256:7f1c0a5f9e1c3b9d2a4e6f8081726354a9b8c7d6e5f4031221b0a99887766554'
kubectl get nodes
