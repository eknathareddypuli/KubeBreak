#!/usr/bin/env bash
# KubeBreak lab pack: kubectl: certificate has expired (s73-expired-certs)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s73-expired-certs. Try the lab first.
ssh cp1 'sudo kubeadm certs check-expiration'
ssh cp1 'sudo kubeadm certs renew all'
ssh cp1 'sudo systemctl restart kubelet'
kubectl get nodes
