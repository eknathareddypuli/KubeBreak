#!/usr/bin/env bash
# KubeBreak lab pack: Locked down and now nothing resolves: egress without DNS (s273-netpol-blocks-dns)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s273-netpol-blocks-dns. Try the lab first.
kubectl patch netpol client-egress -n dnsx --type=json -p '[{"op":"add","path":"/spec/egress/-","value":{"to":[{"namespaceSelector":{"matchLabels":{"kubernetes.io/metadata.name":"kube-system"}}}],"ports":[{"protocol":"UDP","port":53},{"protocol":"TCP","port":53}]}}]'
