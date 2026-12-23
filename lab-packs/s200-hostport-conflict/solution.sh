#!/usr/bin/env bash
# KubeBreak lab pack: hostPort: only two of four replicas can ever run (s200-hostport-conflict)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s200-hostport-conflict. Try the lab first.
kubectl get pods -n edge-lab -o wide
kubectl patch deploy edge -n edge-lab --type=json -p '[{"op":"remove","path":"/spec/template/spec/containers/0/ports/0/hostPort"}]'
kubectl rollout status deploy/edge -n edge-lab
kubectl apply -f - <<'EOF'
apiVersion: v1
kind: Service
metadata:
  name: edge
  namespace: edge-lab
spec:
  type: NodePort
  selector:
    app: edge
  ports:
  - port: 80
    targetPort: 80
    nodePort: 30080
EOF
