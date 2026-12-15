#!/usr/bin/env bash
# KubeDrill lab pack: DNS: every external lookup tries five search domains first (s211-ndots-dnsconfig)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace dns-lab --ignore-not-found

