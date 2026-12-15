#!/usr/bin/env bash
# KubeDrill lab pack: NetworkPolicy: two selectors in one peer, not two peers (s217-netpol-and-or)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace vault --ignore-not-found

