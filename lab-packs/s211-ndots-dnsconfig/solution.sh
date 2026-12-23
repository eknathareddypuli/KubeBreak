#!/usr/bin/env bash
# KubeBreak lab pack: DNS: every external lookup tries five search domains first (s211-ndots-dnsconfig)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s211-ndots-dnsconfig. Try the lab first.
kubectl exec deploy/fetcher -n dns-lab -- cat /etc/resolv.conf
kubectl patch deploy fetcher -n dns-lab --type=merge -p '{"spec":{"template":{"spec":{"dnsConfig":{"options":[{"name":"ndots","value":"1"}]}}}}}'
kubectl rollout status deploy/fetcher -n dns-lab
kubectl exec deploy/fetcher -n dns-lab -- cat /etc/resolv.conf
