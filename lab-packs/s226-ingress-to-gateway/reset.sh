#!/usr/bin/env bash
# KubeDrill lab pack: Migrate an Ingress to the Gateway API (s226-ingress-to-gateway)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace mig --ignore-not-found

