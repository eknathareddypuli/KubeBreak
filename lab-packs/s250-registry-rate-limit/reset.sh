#!/usr/bin/env bash
# KubeDrill lab pack: Registry rate limit: three Deployments stuck on pulls (s250-registry-rate-limit)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace hub --ignore-not-found

