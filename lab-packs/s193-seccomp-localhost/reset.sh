#!/usr/bin/env bash
# KubeDrill lab pack: A pod with a Localhost seccomp profile will not start (s193-seccomp-localhost)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace sec-lab --ignore-not-found

