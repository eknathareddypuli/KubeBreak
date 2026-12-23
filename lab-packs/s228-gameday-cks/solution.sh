#!/usr/bin/env bash
# KubeBreak lab pack: Game day (CKS): four hardening gaps in one namespace (s228-gameday-cks)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s228-gameday-cks. Try the lab first.
kubectl describe rs -n ledger
kubectl patch deploy books -n ledger -p '{"spec":{"template":{"spec":{"securityContext":{"runAsNonRoot":true,"runAsUser":10001,"seccompProfile":{"type":"RuntimeDefault"}},"containers":[{"name":"books","securityContext":{"allowPrivilegeEscalation":false,"capabilities":{"drop":["ALL"]}}}]}}}}'
kubectl delete rolebinding default-admin -n ledger
kubectl apply -f - <<EOF
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny
  namespace: ledger
spec:
  podSelector: {}
  policyTypes: [Ingress]
EOF
kubectl set image deploy/audit-job audit-job=nginx:1.25 -n ledger
kubectl get pods -n ledger
