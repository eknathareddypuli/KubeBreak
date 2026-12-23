#!/usr/bin/env bash
# KubeBreak lab pack: Helm: install with a values file, then upgrade without losing it (s150-helm-values)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s150-helm-values. Try the lab first.
helm repo add kd https://charts.kubebreak.example
helm install shop kd/web -n store --create-namespace -f $HOME/values-prod.yaml
helm upgrade shop kd/web -n store --reuse-values --set image.tag=1.26
helm history shop -n store
