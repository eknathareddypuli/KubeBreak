#!/usr/bin/env bash
# KubeDrill lab pack: StatefulSet rollout "complete" but three pods are still on the old image (s214-sts-finish-rollout)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace queue-lab --ignore-not-found

