#!/usr/bin/env bash
# KubeDrill lab pack: Ingress that never serves: class, TLS Secret, backend port (s247-ingress-three-faults)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace edge --ignore-not-found

