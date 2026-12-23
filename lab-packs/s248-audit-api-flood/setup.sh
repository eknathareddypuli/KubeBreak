#!/usr/bin/env bash
# KubeBreak lab pack: Audit log hunt: who is flooding the API server? (s248-audit-api-flood)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Audit log hunt: who is flooding the API server?"
kubectl create namespace metrics --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: metrics

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: scraper
  namespace: metrics
spec:
  replicas: 1
  selector:
    matchLabels:
      app: scraper
  template:
    metadata:
      labels:
        app: scraper
    spec:
      containers:
      - name: scraper
        image: nginx:1.25
        env:
        - name: POLL_INTERVAL
          value: "1"

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: ServiceAccount
metadata:
  name: scraper
  namespace: metrics

KUBEBREAK_EOF

cat > "$HOME/audit.log" <<'KUBEBREAK_EOF'
2026-12-14T02:10:00Z user=system:serviceaccount:shop:web verb=get resource=pods code=200
2026-12-14T02:11:00Z user=system:serviceaccount:shop:cart verb=get resource=pods code=200
2026-12-14T02:12:00Z user=system:serviceaccount:ops:backup verb=get resource=pods code=200
2026-12-14T02:13:00Z user=system:kube-scheduler verb=get resource=pods code=200
2026-12-14T02:14:00Z user=admin verb=get resource=pods code=200
2026-12-14T02:15:00Z user=system:serviceaccount:shop:web verb=get resource=pods code=200
2026-12-14T02:16:00Z user=system:serviceaccount:shop:cart verb=get resource=pods code=200
2026-12-14T02:17:00Z user=system:serviceaccount:ops:backup verb=get resource=pods code=200
2026-12-14T02:18:00Z user=system:kube-scheduler verb=get resource=pods code=200
2026-12-14T02:19:00Z user=admin verb=get resource=pods code=200
2026-12-14T02:20:00Z user=system:serviceaccount:shop:web verb=get resource=pods code=200
2026-12-14T02:21:00Z user=system:serviceaccount:shop:cart verb=get resource=pods code=200
2026-12-14T02:22:00Z user=system:serviceaccount:ops:backup verb=get resource=pods code=200
2026-12-14T02:23:00Z user=system:kube-scheduler verb=get resource=pods code=200
2026-12-14T02:24:00Z user=admin verb=get resource=pods code=200
2026-12-14T02:25:00Z user=system:serviceaccount:shop:web verb=get resource=pods code=200
2026-12-14T02:26:00Z user=system:serviceaccount:shop:cart verb=get resource=pods code=200
2026-12-14T02:27:00Z user=system:serviceaccount:ops:backup verb=get resource=pods code=200
2026-12-14T02:28:00Z user=system:kube-scheduler verb=get resource=pods code=200
2026-12-14T02:29:00Z user=admin verb=get resource=pods code=200
2026-12-14T02:30:00Z user=system:serviceaccount:shop:web verb=get resource=pods code=200
2026-12-14T02:31:00Z user=system:serviceaccount:shop:cart verb=get resource=pods code=200
2026-12-14T02:32:00Z user=system:serviceaccount:ops:backup verb=get resource=pods code=200
2026-12-14T02:33:00Z user=system:kube-scheduler verb=get resource=pods code=200
2026-12-14T02:34:00Z user=admin verb=get resource=pods code=200
2026-12-14T02:35:00Z user=system:serviceaccount:shop:web verb=get resource=pods code=200
2026-12-14T02:36:00Z user=system:serviceaccount:shop:cart verb=get resource=pods code=200
2026-12-14T02:37:00Z user=system:serviceaccount:ops:backup verb=get resource=pods code=200
2026-12-14T02:38:00Z user=system:kube-scheduler verb=get resource=pods code=200
2026-12-14T02:39:00Z user=admin verb=get resource=pods code=200
2026-12-14T02:40:00Z user=system:serviceaccount:shop:web verb=get resource=pods code=200
2026-12-14T02:41:00Z user=system:serviceaccount:shop:cart verb=get resource=pods code=200
2026-12-14T02:42:00Z user=system:serviceaccount:ops:backup verb=get resource=pods code=200
2026-12-14T02:43:00Z user=system:kube-scheduler verb=get resource=pods code=200
2026-12-14T02:44:00Z user=admin verb=get resource=pods code=200
2026-12-14T02:45:00Z user=system:serviceaccount:shop:web verb=get resource=pods code=200
2026-12-14T02:46:00Z user=system:serviceaccount:shop:cart verb=get resource=pods code=200
2026-12-14T02:47:00Z user=system:serviceaccount:ops:backup verb=get resource=pods code=200
2026-12-14T02:48:00Z user=system:kube-scheduler verb=get resource=pods code=200
2026-12-14T02:49:00Z user=admin verb=get resource=pods code=200
2026-12-14T02:10:00Z user=system:serviceaccount:shop:web verb=get resource=pods code=200
2026-12-14T02:11:00Z user=system:serviceaccount:shop:cart verb=get resource=pods code=200
2026-12-14T02:12:00Z user=system:serviceaccount:ops:backup verb=get resource=pods code=200
2026-12-14T02:13:00Z user=system:kube-scheduler verb=get resource=pods code=200
2026-12-14T02:14:00Z user=admin verb=get resource=pods code=200
2026-12-14T02:15:00Z user=system:serviceaccount:shop:web verb=get resource=pods code=200
2026-12-14T02:16:00Z user=system:serviceaccount:shop:cart verb=get resource=pods code=200
2026-12-14T02:17:00Z user=system:serviceaccount:ops:backup verb=get resource=pods code=200
2026-12-14T02:10:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:11:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:12:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:13:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:14:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:15:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:16:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:17:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:18:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:19:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:20:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:21:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:22:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:23:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:24:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:25:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:26:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:27:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:28:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:29:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:30:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:31:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:32:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:33:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:34:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:35:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:36:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:37:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:38:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:39:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:40:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:41:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:42:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:43:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:44:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:45:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:46:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:47:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:48:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:49:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:10:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:11:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:12:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:13:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:14:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:15:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:16:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:17:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:18:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:19:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:20:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:21:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:22:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:23:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:24:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:25:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:26:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:27:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:28:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:29:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:30:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:31:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:32:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:33:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:34:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:35:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:36:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:37:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:38:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:39:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:40:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:41:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:42:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:43:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:44:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:45:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:46:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:47:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:48:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:49:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:10:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:11:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:12:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:13:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:14:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:15:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:16:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:17:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:18:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200
2026-12-14T02:19:01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200

KUBEBREAK_EOF
kubectl config set-context --current --namespace=metrics >/dev/null
echo "✔ Ready. Namespace: metrics. Read README.md, fix the cluster, then run ./check.sh"
