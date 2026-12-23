#!/usr/bin/env bash
# KubeBreak lab pack: StatefulSet: one broken pod blocks the other two (s208-sts-parallel)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace sts-lab --ignore-not-found

