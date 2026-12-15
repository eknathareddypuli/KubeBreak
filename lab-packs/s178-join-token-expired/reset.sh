#!/usr/bin/env bash
# KubeDrill lab pack: The node will not join: the saved join command is a day old (s178-join-token-expired)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace join-lab --ignore-not-found

