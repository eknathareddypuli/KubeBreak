#!/usr/bin/env bash
# KubeDrill lab pack: Restore etcd from the right snapshot (s115-etcd-restore)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s115-etcd-restore. Try the lab first.
ls -l /backup
etcdctl snapshot status /backup/etcd-0900.db
etcdctl snapshot restore /backup/etcd-0900.db --data-dir=/var/lib/etcd-restore
sed -i 's#path: /var/lib/etcd$#path: /var/lib/etcd-restore#' /etc/kubernetes/manifests/etcd.yaml
kubectl get pods -n orders
