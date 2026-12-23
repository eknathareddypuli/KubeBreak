#!/usr/bin/env bash
# KubeBreak lab pack: Audit policy: the first matching rule wins (s222-audit-rule-order)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Audit policy: the first matching rule wins"
kubectl create namespace default --dry-run=client -o yaml | kubectl apply -f -


cat > "$HOME/audit-policy.yaml" <<'KUBEBREAK_EOF'
apiVersion: audit.k8s.io/v1
kind: Policy
rules:
- level: Metadata
- level: None
  verbs: ["get", "list"]
  resources:
  - group: ""
    resources: ["events"]
- level: RequestResponse
  resources:
  - group: ""
    resources: ["pods/exec"]
- level: Metadata
  resources:
  - group: ""
    resources: ["secrets"]

KUBEBREAK_EOF
kubectl config set-context --current --namespace=default >/dev/null
echo "✔ Ready. Namespace: default. Read README.md, fix the cluster, then run ./check.sh"
