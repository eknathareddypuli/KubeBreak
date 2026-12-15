#!/usr/bin/env bash
# KubeDrill lab pack: Falco: alert on unexpected outbound connections from containers (s196-falco-outbound)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace default --ignore-not-found

