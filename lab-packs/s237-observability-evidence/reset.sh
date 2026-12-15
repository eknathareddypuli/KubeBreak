#!/usr/bin/env bash
# KubeDrill lab pack: Observability: read the sidecar, keep the evidence, then fix the probes (s237-observability-evidence)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace obs --ignore-not-found

