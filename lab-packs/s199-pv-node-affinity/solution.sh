#!/usr/bin/env bash
# KubeDrill lab pack: Volume node affinity conflict: the disk is on a different node (s199-pv-node-affinity)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s199-pv-node-affinity. Try the lab first.
kubectl describe pod db -n pvaff-lab
kubectl delete -f /root/db/pod.yaml -f /root/db/pvc.yaml -f /root/db/pv.yaml
sed -i 's/worker9/worker2/' /root/db/pv.yaml
kubectl apply -f /root/db/pv.yaml
kubectl apply -f /root/db/pvc.yaml
kubectl apply -f /root/db/pod.yaml
kubectl get pod db -n pvaff-lab -o wide
