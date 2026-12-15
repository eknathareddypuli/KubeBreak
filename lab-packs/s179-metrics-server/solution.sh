#!/usr/bin/env bash
# KubeDrill lab pack: `kubectl top` says "Metrics API not available" (s179-metrics-server)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s179-metrics-server. Try the lab first.
kubectl get pods -n kube-system -l k8s-app=metrics-server
kubectl set image deploy/metrics-server metrics-server=registry.k8s.io/metrics-server/metrics-server:v0.7.1 -n kube-system
kubectl rollout status deploy/metrics-server -n kube-system
kubectl top nodes > /root/nodes-usage.txt
