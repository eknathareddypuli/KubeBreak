#!/usr/bin/env bash
# KubeDrill lab pack: Inventory report: custom columns, sorted output and a jsonpath value (s221-inventory-report)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s221-inventory-report. Try the lab first.
kubectl get pods -n inv -o custom-columns=NAME:.metadata.name,IMAGE:.spec.containers[0].image > images.txt
kubectl get pods -n inv --sort-by=.metadata.creationTimestamp -o name > oldest.txt
kubectl get pod api -n inv -o jsonpath='{.spec.nodeName}' > node.txt
cat node.txt
