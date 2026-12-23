#!/usr/bin/env bash
# KubeBreak lab pack: Incident: checkout is down (three faults) (s240-incident-checkout-down)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace store --ignore-not-found

