#!/usr/bin/env bash
# KubeBreak lab pack: Storage: StatefulSet claims name a class that does not exist (s290-sts-missing-class)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace db --ignore-not-found

