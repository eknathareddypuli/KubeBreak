#!/usr/bin/env bash
# KubeDrill lab pack: kubectl says connection refused: the API server is down (s175-apiserver-etcd)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s175-apiserver-etcd. Try the lab first.
crictl ps -a
crictl logs c3c383df01d18
grep listen-client /etc/kubernetes/manifests/etcd.yaml
sed -i 's#127.0.0.1:2381#127.0.0.1:2379#' /etc/kubernetes/manifests/kube-apiserver.yaml
kubectl scale deploy shop -n apiserver-lab --replicas=3
