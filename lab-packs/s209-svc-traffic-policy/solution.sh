#!/usr/bin/env bash
# KubeBreak lab pack: Service: keep client IPs and sticky sessions (s209-svc-traffic-policy)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s209-svc-traffic-policy. Try the lab first.
sed -i 's/type: ClusterIP/type: NodePort/' /root/api/svc.yaml
kubectl apply -f /root/api/svc.yaml
kubectl get svc api -n edge-svc
