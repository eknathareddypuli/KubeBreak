#!/usr/bin/env bash
# KubeDrill lab pack: Legacy master label: Pending after a cluster rebuild (s245-legacy-master-selector)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s245-legacy-master-selector. Try the lab first.
kubectl patch deploy batch-runner -n legacy --type=json -p '[{"op":"replace","path":"/spec/template/spec/nodeSelector","value":{"node-role.kubernetes.io/control-plane":""}},{"op":"add","path":"/spec/template/spec/tolerations","value":[{"key":"node-role.kubernetes.io/control-plane","operator":"Exists","effect":"NoSchedule"}]}]'
kubectl get pods -n legacy -o wide
