#!/usr/bin/env bash
# KubeDrill lab pack: Helm release drift: someone scaled it with kubectl (s224-helm-drift)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace store-h --ignore-not-found

