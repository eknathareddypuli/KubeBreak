#!/usr/bin/env bash
# KubeBreak lab pack: Right-size requests from VPA-style recommendations (s87-rightsizing)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace cost --ignore-not-found

