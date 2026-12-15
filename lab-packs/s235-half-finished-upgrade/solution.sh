#!/usr/bin/env bash
# KubeDrill lab pack: Recover a half-finished upgrade left by the night shift (s235-half-finished-upgrade)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s235-half-finished-upgrade. Try the lab first.
ssh worker1 'journalctl -u kubelet'
ssh worker1 'sudo swapoff -a'
ssh worker1 'sudo systemctl restart kubelet'
kubectl uncordon worker1
kubectl drain worker2 --ignore-daemonsets --delete-emptydir-data
ssh worker2 'sudo apt-get install -y kubeadm=1.34.0-1.1'
ssh worker2 'sudo kubeadm upgrade node'
ssh worker2 'sudo apt-get install -y kubelet=1.34.0-1.1'
ssh worker2 'sudo systemctl restart kubelet'
kubectl uncordon worker2
kubectl get nodes
