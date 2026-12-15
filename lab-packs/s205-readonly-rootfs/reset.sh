#!/usr/bin/env bash
# KubeDrill lab pack: Read-only root filesystem: nginx crashes at start (s205-readonly-rootfs)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace rofs-lab --ignore-not-found

