#!/usr/bin/env bash
# KubeBreak lab pack: Rotated the Secret, nothing changed: env versus volume, and a newline (s272-secret-env-vs-volume)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s272-secret-env-vs-volume. Try the lab first.
kubectl create secret generic token --from-literal=value=abc --dry-run=client -o yaml -n creds | kubectl apply -n creds -f -
kubectl patch deploy billing -n creds --type=json -p '[{"op":"remove","path":"/spec/template/spec/containers/0/env"},{"op":"add","path":"/spec/template/spec/containers/0/volumeMounts","value":[{"name":"tok","mountPath":"/etc/token"}]},{"op":"add","path":"/spec/template/spec/volumes","value":[{"name":"tok","secret":{"secretName":"token"}}]}]'
