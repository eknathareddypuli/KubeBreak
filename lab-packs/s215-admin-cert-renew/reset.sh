#!/usr/bin/env bash
# KubeDrill lab pack: Only the admin certificate expired: renew it and refresh the kubeconfig (s215-admin-cert-renew)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace shop --ignore-not-found

