#!/usr/bin/env bash
# KubeDrill lab pack: ErrImageNeverPull: the image is not on the node (s202-pull-policy-never)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace pull-lab --ignore-not-found

