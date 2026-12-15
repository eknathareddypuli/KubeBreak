#!/usr/bin/env bash
# KubeDrill lab pack: kubectl apply is refused: requests above limits (s201-requests-above-limits)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace req-lab --ignore-not-found

