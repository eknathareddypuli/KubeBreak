#!/usr/bin/env bash
# KubeBreak lab pack: Ingress: /api/v1 returns 404 and / returns 503 (s220-ingress-pathtype-port)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace shop --ignore-not-found

