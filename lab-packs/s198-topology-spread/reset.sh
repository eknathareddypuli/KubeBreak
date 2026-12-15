#!/usr/bin/env bash
# KubeDrill lab pack: Topology spread: three pods stay Pending with free nodes (s198-topology-spread)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace spread-lab --ignore-not-found

