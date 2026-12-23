#!/usr/bin/env bash
# KubeBreak lab pack: A noisy namespace: fix the one real fault, leave the rest alone (s233-noisy-namespace)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s233-noisy-namespace. Try the lab first.
kubectl get endpoints checkout -n depot
kubectl patch svc checkout -n depot --type=json -p '[{"op":"replace","path":"/spec/ports/0/targetPort","value":80}]'
kubectl get endpoints checkout -n depot
