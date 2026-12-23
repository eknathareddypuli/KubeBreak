#!/usr/bin/env bash
# KubeBreak lab pack: Pods will not create: dead admission webhook (s72-dead-webhook)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s72-dead-webhook. Try the lab first.
kubectl get events -n shop
kubectl get endpoints -n policy
kubectl scale deploy policy-hook -n policy --replicas=1
kubectl get pods -n shop
