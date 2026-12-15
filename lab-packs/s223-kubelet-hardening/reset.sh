#!/usr/bin/env bash
# KubeDrill lab pack: Kubelet config: anonymous access, AlwaysAllow and the read-only port (s223-kubelet-hardening)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace default --ignore-not-found

