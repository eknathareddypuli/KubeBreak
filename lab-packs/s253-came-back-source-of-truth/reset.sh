#!/usr/bin/env bash
# KubeDrill lab pack: It came back: the release job re-applies the bad image (s253-came-back-source-of-truth)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace rel --ignore-not-found

