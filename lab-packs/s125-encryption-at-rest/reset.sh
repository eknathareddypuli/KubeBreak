#!/usr/bin/env bash
# KubeDrill lab pack: Encrypt Secrets at rest in etcd (s125-encryption-at-rest)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace secops --ignore-not-found

