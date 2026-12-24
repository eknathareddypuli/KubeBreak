#!/usr/bin/env bash
# KubeBreak lab pack: Policy engine: which of these Pods would the policy block? (s282-policy-read)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Policy engine: which of these Pods would the policy block?"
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
mkdir -p "$HOME/pods"
cat > "$HOME/pods/a.yaml" <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: pod-a
  labels:
    team: payments
spec:
  containers:
  - name: c
    image: nginx:1.27

KUBEBREAK_EOF
mkdir -p "$HOME/pods"
cat > "$HOME/pods/b.yaml" <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: pod-b
  labels:
    app: web
spec:
  containers:
  - name: c
    image: nginx:1.27

KUBEBREAK_EOF
mkdir -p "$HOME/pods"
cat > "$HOME/pods/c.yaml" <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: pod-c
spec:
  containers:
  - name: c
    image: nginx:1.27

KUBEBREAK_EOF
kubectl config set-context --current --namespace=default >/dev/null
echo "✔ Ready. Namespace: default. Read README.md, fix the cluster, then run ./check.sh"
