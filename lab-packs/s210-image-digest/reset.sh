#!/usr/bin/env bash
# KubeDrill lab pack: Digest pinning: one image reference is malformed (s210-image-digest)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace supply-lab --ignore-not-found

