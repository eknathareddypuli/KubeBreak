#!/usr/bin/env bash
# KubeBreak lab pack: Service: keep client IPs and sticky sessions (s209-svc-traffic-policy)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace edge-svc --ignore-not-found

