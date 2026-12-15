#!/usr/bin/env bash
# KubeDrill lab pack: Add a context, then do three jobs in three clusters (s239-add-context-then-work)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s239-add-context-then-work. Try the lab first.
kubectl config get-contexts
kubectl config set-context prod --cluster=kubedrill --user=ops --namespace=payments
kubectl config use-context prod
kubectl config current-context
kubectl scale deploy api --replicas=3
kubectl config use-context staging
kubectl create configmap banner --from-literal=TEXT=freeze
kubectl config use-context dev
kubectl config current-context
