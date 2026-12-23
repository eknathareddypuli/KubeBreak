#!/usr/bin/env bash
# KubeBreak lab pack: kube-proxy crash-loops after a config change (s176-kube-proxy-mode)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s176-kube-proxy-mode. Try the lab first.
kubectl get pods -n kube-system -l k8s-app=kube-proxy
kubectl logs ds/kube-proxy -n kube-system
kubectl get cm kube-proxy -n kube-system -o yaml | sed 's/ipvss/iptables/' | kubectl replace -f -
kubectl rollout restart ds/kube-proxy -n kube-system
kubectl get pods -n kube-system -l k8s-app=kube-proxy
