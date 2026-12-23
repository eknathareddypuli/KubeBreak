#!/usr/bin/env bash
# KubeBreak lab pack: Incident: work stopped landing after maintenance (s243-incident-node-trouble)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s243-incident-node-trouble. Try the lab first.
kubectl get nodes --show-labels
kubectl label node worker2 pool=batch
kubectl uncordon worker2
kubectl describe node worker2
kubectl patch deploy batch -n jobs --type=json -p '[{"op":"add","path":"/spec/template/spec/tolerations","value":[{"key":"maintenance","operator":"Equal","value":"true","effect":"NoSchedule"}]}]'
kubectl get pods -n jobs -o wide
