#!/usr/bin/env bash
# KubeBreak lab pack: It came back: the autoscaler undoes the manual scale (s254-came-back-hpa)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s254-came-back-hpa. Try the lab first.
kubectl scale deployment/api --replicas=6 -n scale
