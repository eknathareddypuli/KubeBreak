#!/usr/bin/env bash
# KubeBreak lab pack: New pods stay Pending and there are no events at all (s173-scheduler-down)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s173-scheduler-down. Try the lab first.
kubectl get pods -n sched-lab
kubectl get pods -n kube-system
kubectl logs kube-scheduler-cp1 -n kube-system
sed -i 's/--bind-adress=/--bind-address=/' /etc/kubernetes/manifests/kube-scheduler.yaml
kubectl get pods -n sched-lab
