#!/usr/bin/env bash
# KubeDrill lab pack: Deployment has no pods: its ServiceAccount does not exist (s218-missing-sa-view)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s218-missing-sa-view. Try the lab first.
kubectl get events -n metrics
kubectl create serviceaccount metrics-reader -n metrics
kubectl create rolebinding metrics-view -n metrics --clusterrole=view --serviceaccount=metrics:metrics-reader
kubectl get pods -n metrics
