#!/usr/bin/env bash
# KubeBreak lab pack: StatefulSet rollout "complete" but three pods are still on the old image (s214-sts-finish-rollout)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s214-sts-finish-rollout. Try the lab first.
kubectl patch sts queue -n queue-lab -p '{"spec":{"updateStrategy":{"rollingUpdate":{"partition":0}}}}'
kubectl rollout status sts/queue -n queue-lab
kubectl get pods -n queue-lab
