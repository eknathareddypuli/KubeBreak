#!/usr/bin/env bash
# KubeBreak lab pack: Restore the one deleted object from last night's backup, not all of them (s236-selective-restore)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s236-selective-restore. Try the lab first.
cat /root/backup/ledger.yaml
kubectl get all,cm -n ledger
kubectl create -f /root/backup/ledger.yaml
kubectl rollout status deploy/api -n ledger
kubectl get cm settings -n ledger -o jsonpath="{.data.MODE}"
