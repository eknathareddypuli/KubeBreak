#!/usr/bin/env bash
# KubeDrill lab pack: Only images from the internal registry: a ValidatingAdmissionPolicy (s192-registry-policy)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace reg-lab --ignore-not-found

