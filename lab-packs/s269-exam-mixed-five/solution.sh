#!/usr/bin/env bash
# KubeBreak lab pack: Mixed five: small tasks, one clock (s269-exam-mixed-five)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s269-exam-mixed-five. Try the lab first.
kubectl scale deploy front --replicas=4 -n mix
kubectl label deploy front tier=web -n mix
kubectl set image deploy/back back=nginx:1.26 -n mix
kubectl expose deploy back --port=8080 --target-port=80 -n mix
kubectl create cm limits --from-literal=max=10 -n mix
