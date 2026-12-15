#!/usr/bin/env bash
# KubeDrill lab pack: Replace a long-lived token Secret with a projected token (s246-no-longlived-token)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace ci --ignore-not-found

