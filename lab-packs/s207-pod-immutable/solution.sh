#!/usr/bin/env bash
# KubeBreak lab pack: A bare Pod refuses the new CPU limit (s207-pod-immutable)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s207-pod-immutable. Try the lab first.
kubectl replace --force -f /root/runner/pod.yaml
kubectl get pod batch-runner -n podimm-lab
