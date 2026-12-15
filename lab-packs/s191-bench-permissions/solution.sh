#!/usr/bin/env bash
# KubeDrill lab pack: kube-bench FAILs: fix file permissions and ownership (s191-bench-permissions)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s191-bench-permissions. Try the lab first.
cat /root/kube-bench.txt
stat -c '%a %U:%G' /etc/kubernetes/manifests/kube-apiserver.yaml /etc/kubernetes/kubelet.conf
chmod 600 /etc/kubernetes/manifests/kube-apiserver.yaml
chmod 600 /etc/kubernetes/kubelet.conf /etc/systemd/system/kubelet.service.d/10-kubeadm.conf
chown -R etcd:etcd /var/lib/etcd
ls -ld /var/lib/etcd
