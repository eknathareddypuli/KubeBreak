#!/usr/bin/env bash
# KubeBreak lab pack: Writes fail with "database space exceeded" (s181-etcd-nospace)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s181-etcd-nospace. Try the lab first.
etcdctl endpoint status --write-out=json
etcdctl alarm list
etcdctl compact 48210
etcdctl defrag
etcdctl alarm disarm
kubectl create configmap ok -n etcd-lab --from-literal=a=b
