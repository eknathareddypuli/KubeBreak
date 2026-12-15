#!/usr/bin/env bash
# KubeDrill lab pack: Memory pressure: who gets evicted first? (s86-qos-eviction)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s86-qos-eviction. Try the lab first.
kubectl describe node worker1
kubectl set resources deploy/batchjob -n shop --limits=cpu=200m,memory=256Mi --requests=cpu=100m,memory=128Mi
kubectl set resources deploy/api -n shop --limits=cpu=200m,memory=128Mi --requests=cpu=200m,memory=128Mi
kubectl get pods -n shop -o wide
