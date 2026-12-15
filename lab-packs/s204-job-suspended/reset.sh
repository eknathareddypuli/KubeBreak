#!/usr/bin/env bash
# KubeDrill lab pack: The Job exists but never runs: suspended (s204-job-suspended)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace jobs-lab --ignore-not-found

