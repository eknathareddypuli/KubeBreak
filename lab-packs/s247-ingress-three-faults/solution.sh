#!/usr/bin/env bash
# KubeBreak lab pack: Ingress that never serves: class, TLS Secret, backend port (s247-ingress-three-faults)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s247-ingress-three-faults. Try the lab first.
kubectl patch ingress site -n edge --type=json -p '[{"op":"add","path":"/spec/ingressClassName","value":"nginx"},{"op":"replace","path":"/spec/rules/0/http/paths/0/backend/service/port/number","value":80}]'
kubectl create secret generic site-tls --from-literal=tls.crt=LS0tZmFrZQ== --from-literal=tls.key=LS0tZmFrZQ== -n edge
