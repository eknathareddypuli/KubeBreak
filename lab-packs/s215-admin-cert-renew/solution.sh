#!/usr/bin/env bash
# KubeBreak lab pack: Only the admin certificate expired: renew it and refresh the kubeconfig (s215-admin-cert-renew)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s215-admin-cert-renew. Try the lab first.
ssh cp1 'sudo kubeadm certs check-expiration'
ssh cp1 'sudo kubeadm certs renew admin.conf'
scp cp1:/etc/kubernetes/admin.conf ~/.kube/config
kubectl get nodes
