#!/usr/bin/env bash
# KubeBreak lab pack: Harden the kubelet: no anonymous access, no AlwaysAllow, no read-only port (s190-kubelet-hardening)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace default --ignore-not-found

