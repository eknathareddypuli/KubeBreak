#!/usr/bin/env bash
# KubeBreak lab pack: Speed run: five objects, no YAML file (s266-imperative-only)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s266-imperative-only. Try the lab first.
kubectl create deployment web --image=nginx:1.25 --replicas=3 -n speed
kubectl expose deployment web --port=80 -n speed
kubectl create job once --image=busybox:1.36 -n speed -- echo done
kubectl create cronjob tick --image=busybox:1.36 --schedule="*/10 * * * *" -n speed -- date
kubectl create configmap cfg --from-literal=a=1 -n speed
