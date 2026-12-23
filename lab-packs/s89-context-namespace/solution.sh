#!/usr/bin/env bash
# KubeBreak lab pack: Set up kubeconfig contexts for two environments (s89-context-namespace)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s89-context-namespace. Try the lab first.
kubectl config get-contexts
kubectl config set-context staging --cluster=kubebreak --user=dev --namespace=staging-app
kubectl config set-context prod --cluster=kubebreak --user=dev --namespace=prod-app
kubectl config use-context staging
kubectl config current-context
kubectl scale deploy api --replicas=3
kubectl get pods
