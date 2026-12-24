#!/usr/bin/env bash
# KubeBreak lab pack: Policy engine: write a policy that blocks the latest tag (s283-policy-write)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Policy engine: write a policy that blocks the latest tag"
kubectl create namespace default --dry-run=client -o yaml | kubectl apply -f -


mkdir -p "$HOME/policy"
cat > "$HOME/policy/require-team-label.yaml" <<'KUBEBREAK_EOF'
apiVersion: kyverno.io/v1
kind: ClusterPolicy
metadata:
  name: require-team-label
spec:
  validationFailureAction: Enforce
  rules:
  - name: check-team
    match:
      any:
      - resources:
          kinds: [Pod]
    validate:
      message: "label team is required"
      pattern:
        metadata:
          labels:
            team: "?*"

KUBEBREAK_EOF
kubectl config set-context --current --namespace=default >/dev/null
echo "✔ Ready. Namespace: default. Read README.md, fix the cluster, then run ./check.sh"
