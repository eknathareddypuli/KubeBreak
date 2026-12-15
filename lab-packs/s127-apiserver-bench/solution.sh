#!/usr/bin/env bash
# KubeDrill lab pack: Fix the failed API-server checks from a CIS scan (s127-apiserver-bench)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s127-apiserver-bench. Try the lab first.
cat $HOME/bench.txt
cp /etc/kubernetes/manifests/kube-apiserver.yaml $HOME/kube-apiserver.yaml.bak
sed -i 's/--authorization-mode=AlwaysAllow/--authorization-mode=Node,RBAC/' /etc/kubernetes/manifests/kube-apiserver.yaml
sed -i 's/--anonymous-auth=true/--anonymous-auth=false/' /etc/kubernetes/manifests/kube-apiserver.yaml
sed -i 's/--profiling=true/--profiling=false/' /etc/kubernetes/manifests/kube-apiserver.yaml
