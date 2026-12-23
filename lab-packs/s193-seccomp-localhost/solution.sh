#!/usr/bin/env bash
# KubeBreak lab pack: A pod with a Localhost seccomp profile will not start (s193-seccomp-localhost)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s193-seccomp-localhost. Try the lab first.
kubectl describe pod locked -n sec-lab
mkdir -p /var/lib/kubelet/seccomp/profiles
cp /root/profiles/block-chmod.json /var/lib/kubelet/seccomp/profiles/block-chmod.json
kubectl get pod locked -n sec-lab
