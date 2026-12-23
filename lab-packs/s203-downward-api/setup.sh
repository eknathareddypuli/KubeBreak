#!/usr/bin/env bash
# KubeBreak lab pack: Downward API: pass the node name and pod IP to the container (s203-downward-api)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Downward API: pass the node name and pod IP to the container"
kubectl create namespace down-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: down-lab

KUBEBREAK_EOF

cat > '/root/agent/pod.yaml' <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: agent
  namespace: down-lab
spec:
  containers:
  - name: agent
    image: busybox:1.36
    command: ["sleep", "3600"]
    env:
    - name: NODE_NAME
      valueFrom:
        fieldRef:
          fieldPath: spec.nodename
    - name: POD_IP
      valueFrom:
        fieldRef:
          fieldPath: status.podIP

KUBEBREAK_EOF
kubectl config set-context --current --namespace=down-lab >/dev/null
echo "✔ Ready. Namespace: down-lab. Read README.md, fix the cluster, then run ./check.sh"
