#!/usr/bin/env bash
# KubeDrill lab pack: Observability: read the sidecar, keep the evidence, then fix the probes (s237-observability-evidence)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s237-observability-evidence. Try the lab first.
kubectl get pods -n obs
kubectl logs $(kubectl get pods -n obs -o jsonpath='{.items[0].metadata.name}') -n obs -c audit > /root/audit.log
kubectl get events -n obs --field-selector type=Warning > /root/warn.txt
kubectl patch deploy orders -n obs --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/readinessProbe/httpGet/path","value":"/"},{"op":"add","path":"/spec/template/spec/containers/0/livenessProbe","value":{"httpGet":{"path":"/","port":80},"periodSeconds":10,"failureThreshold":3}}]'
kubectl rollout status deploy/orders -n obs
