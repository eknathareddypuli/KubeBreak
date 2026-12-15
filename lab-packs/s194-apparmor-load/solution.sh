#!/usr/bin/env bash
# KubeDrill lab pack: AppArmor profile named in the pod but not loaded on the node (s194-apparmor-load)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s194-apparmor-load. Try the lab first.
aa-status
apparmor_parser -r /etc/apparmor.d/k8s-deny-write
aa-status
kubectl get pod writer -n aa-lab
