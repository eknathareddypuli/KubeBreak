#!/usr/bin/env bash
# KubeDrill lab pack: Runtime alert: who spawned a shell in production? (s126-runtime-alert)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Runtime alert: who spawned a shell in production?"
kubectl create namespace prod-r --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: billing
  namespace: prod-r
spec:
  replicas: 2
  selector:
    matchLabels:
      app: billing
  template:
    metadata:
      labels:
        app: billing
    spec:
      containers:
      - name: billing
        image: nginx:1.25

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: report-job-7c4
  namespace: prod-r
  labels:
    app: report
spec:
  containers:
  - name: report-job-7c4
    image: nginx:1.25

KUBEDRILL_EOF

cat > '/var/log/falco/events.log' <<'KUBEDRILL_EOF'
10:01:12 Notice Outbound connection to a known package mirror (pod=billing-5d8f7b-abcde ns=prod-r)
10:03:40 Warning Read sensitive file untrusted (file=/etc/shadow pod=report-job-7c4 ns=prod-r user=root)
10:03:41 Critical Terminal shell in container (shell=bash pod=report-job-7c4 ns=prod-r user=root cmdline=bash -i)
10:05:02 Notice Package management process launched (pod=billing-5d8f7b-fghij ns=prod-r)
10:07:19 Warning Unexpected outbound connection to 185.199.0.9:4444 (pod=report-job-7c4 ns=prod-r)
10:09:55 Notice Container started (pod=billing-5d8f7b-abcde ns=prod-r)

KUBEDRILL_EOF
kubectl config set-context --current --namespace=prod-r >/dev/null
echo "✔ Ready. Namespace: prod-r. Read README.md, fix the cluster, then run ./check.sh"
