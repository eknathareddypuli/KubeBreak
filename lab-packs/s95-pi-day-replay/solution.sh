#!/usr/bin/env bash
# KubeBreak lab pack: Incident: the Pi-Day replay (s95-pi-day-replay)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s95-pi-day-replay. Try the lab first.
ssh cp1 'sudo kubeadm certs check-expiration'
ssh cp1 'sudo kubeadm certs renew all'
ssh cp1 'sudo systemctl restart kubelet'
kubectl scale deploy policy-hook -n policy --replicas=1
kubectl patch cm stuck -n legacy --type=merge -p '{"metadata":{"finalizers":null}}'
kubectl get pods -n shop
