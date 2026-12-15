#!/usr/bin/env bash
# KubeDrill lab pack: StatefulSet canary: update only the last pod (s213-sts-canary)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace canary-lab --ignore-not-found

