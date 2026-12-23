#!/usr/bin/env bash
# KubeBreak lab pack: Upgrade the cluster when a PodDisruptionBudget blocks the first drain (s234-upgrade-through-pdb)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s234-upgrade-through-pdb. Try the lab first.
ssh cp1 'sudo kubeadm upgrade plan'
ssh cp1 'sudo apt-get install -y kubeadm=1.34.0-1.1'
ssh cp1 'sudo kubeadm upgrade apply v1.34.0 -y'
ssh cp1 'sudo apt-get install -y kubelet=1.34.0-1.1 kubectl=1.34.0-1.1'
ssh cp1 'sudo systemctl restart kubelet'
kubectl get pdb -n shop
kubectl patch pdb web-pdb -n shop -p '{"spec":{"minAvailable":2}}'
kubectl drain worker1 --ignore-daemonsets --delete-emptydir-data
ssh worker1 'sudo apt-get install -y kubeadm=1.34.0-1.1'
ssh worker1 'sudo kubeadm upgrade node'
ssh worker1 'sudo apt-get install -y kubelet=1.34.0-1.1'
ssh worker1 'sudo systemctl restart kubelet'
kubectl uncordon worker1
kubectl drain worker2 --ignore-daemonsets --delete-emptydir-data
ssh worker2 'sudo apt-get install -y kubeadm=1.34.0-1.1'
ssh worker2 'sudo kubeadm upgrade node'
ssh worker2 'sudo apt-get install -y kubelet=1.34.0-1.1'
ssh worker2 'sudo systemctl restart kubelet'
kubectl uncordon worker2
kubectl get nodes
