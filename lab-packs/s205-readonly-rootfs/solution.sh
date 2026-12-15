#!/usr/bin/env bash
# KubeDrill lab pack: Read-only root filesystem: nginx crashes at start (s205-readonly-rootfs)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s205-readonly-rootfs. Try the lab first.
kubectl get pods -n rofs-lab
kubectl logs $(kubectl get pods -n rofs-lab -o jsonpath='{.items[0].metadata.name}') -n rofs-lab > /root/rofs.log
kubectl patch deploy site -n rofs-lab --type=json -p '[{"op":"add","path":"/spec/template/spec/volumes","value":[{"name":"cache","emptyDir":{}},{"name":"run","emptyDir":{}}]},{"op":"add","path":"/spec/template/spec/containers/0/volumeMounts","value":[{"name":"cache","mountPath":"/var/cache/nginx"},{"name":"run","mountPath":"/var/run"}]}]'
kubectl rollout status deploy/site -n rofs-lab
