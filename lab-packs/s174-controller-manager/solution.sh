#!/usr/bin/env bash
# KubeDrill lab pack: A Deployment creates no ReplicaSet (s174-controller-manager)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s174-controller-manager. Try the lab first.
kubectl get rs -n cm-lab
kubectl get pods -n kube-system
kubectl logs kube-controller-manager-cp1 -n kube-system
ls /etc/kubernetes/pki
sed -i 's#ca.keyy#ca.key#' /etc/kubernetes/manifests/kube-controller-manager.yaml
kubectl get rs,pods -n cm-lab
