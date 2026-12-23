#!/usr/bin/env bash
# KubeBreak lab pack: CRD accepts anything: add a required field and an enum (s259-crd-required-fields)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: CRD accepts anything: add a required field and an enum"
kubectl create namespace default --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: backups.ops.example.io
spec:
  group: ops.example.io
  scope: Namespaced
  names: {plural: backups, singular: backup, kind: Backup}
  versions:
  - name: v1
    served: true
    storage: true
    schema:
      openAPIV3Schema:
        type: object
        properties:
          spec:
            type: object
            properties:
              schedule: {type: string}
              kind: {type: string}

KUBEBREAK_EOF

cat > "$HOME/bad.yaml" <<'KUBEBREAK_EOF'
apiVersion: ops.example.io/v1
kind: Backup
metadata:
  name: broken
spec:
  kind: full

KUBEBREAK_EOF
cat > "$HOME/good.yaml" <<'KUBEBREAK_EOF'
apiVersion: ops.example.io/v1
kind: Backup
metadata:
  name: nightly
spec:
  schedule: "0 2 * * *"
  kind: incremental

KUBEBREAK_EOF
kubectl config set-context --current --namespace=default >/dev/null
echo "✔ Ready. Namespace: default. Read README.md, fix the cluster, then run ./check.sh"
