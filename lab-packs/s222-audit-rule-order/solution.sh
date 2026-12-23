#!/usr/bin/env bash
# KubeBreak lab pack: Audit policy: the first matching rule wins (s222-audit-rule-order)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s222-audit-rule-order. Try the lab first.
cat $HOME/audit-policy.yaml
cat > $HOME/audit-policy.yaml <<EOF
apiVersion: audit.k8s.io/v1
kind: Policy
rules:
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
- level: Metadata
EOF
cat $HOME/audit-policy.yaml
