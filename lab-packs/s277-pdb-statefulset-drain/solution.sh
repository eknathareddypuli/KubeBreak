#!/usr/bin/env bash
# KubeBreak lab pack: Drain hangs on a StatefulSet: the budget allows zero disruptions (s277-pdb-statefulset-drain)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s277-pdb-statefulset-drain. Try the lab first.
kubectl patch pdb store-pdb -n data -p '{"spec":{"minAvailable":2}}'
kubectl drain worker1 --ignore-daemonsets --delete-emptydir-data
