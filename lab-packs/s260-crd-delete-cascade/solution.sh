#!/usr/bin/env bash
# KubeBreak lab pack: Remove a CRD without losing its data (s260-crd-delete-cascade)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s260-crd-delete-cascade. Try the lab first.
kubectl get widgets -o yaml > /root/widgets-backup.yaml
kubectl delete crd widgets.shop.example.io
