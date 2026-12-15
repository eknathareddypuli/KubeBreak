#!/usr/bin/env bash
# KubeDrill lab pack: Pod refuses to start: runAsNonRoot with an image that runs as root (s219-runasnonroot)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace hardened --ignore-not-found

