#!/usr/bin/env bash
# KubeBreak lab pack: Generate YAML, edit it, apply it (s268-dry-run-edit)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s268-dry-run-edit. Try the lab first.
kubectl create deployment report --image=nginx:1.25 -n gen --dry-run=client -o yaml > $HOME/report.yaml
sed -i 's/replicas: 1/replicas: 2/' $HOME/report.yaml
sed -i 's/image: nginx:1.25/image: nginx:1.25\n          resources: {limits: {cpu: 200m}}/' $HOME/report.yaml
kubectl apply -f $HOME/report.yaml
