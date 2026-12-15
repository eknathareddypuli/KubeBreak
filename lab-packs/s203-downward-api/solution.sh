#!/usr/bin/env bash
# KubeDrill lab pack: Downward API: pass the node name and pod IP to the container (s203-downward-api)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s203-downward-api. Try the lab first.
sed -i 's/spec.nodename/spec.nodeName/' /root/agent/pod.yaml
kubectl apply -f /root/agent/pod.yaml
kubectl wait --for=condition=Ready pod/agent -n down-lab
kubectl exec agent -n down-lab -- printenv NODE_NAME > /root/node.txt
