#!/usr/bin/env bash
# KubeBreak lab pack: Fix the failed API-server checks from a CIS scan (s127-apiserver-bench)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Fix the failed API-server checks from a CIS scan"
kubectl create namespace bench --dry-run=client -o yaml | kubectl apply -f -


cat > "$HOME/bench.txt" <<'KUBEBREAK_EOF'
[FAIL] 1.2.1 Ensure that the --anonymous-auth argument is set to false
[FAIL] 1.2.7 Ensure that the --authorization-mode argument is not set to AlwaysAllow
[FAIL] 1.2.16 Ensure that the --profiling argument is set to false
[PASS] 1.2.26 Ensure that the --tls-cert-file and --tls-private-key-file arguments are set

KUBEBREAK_EOF
cat > '/etc/kubernetes/manifests/kube-apiserver.yaml' <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: kube-apiserver
  namespace: kube-system
spec:
  containers:
  - name: kube-apiserver
    image: registry.k8s.io/kube-apiserver:v1.34.0
    command:
    - kube-apiserver
    - --advertise-address=192.168.49.2
    - --anonymous-auth=true
    - --authorization-mode=AlwaysAllow
    - --profiling=true
    - --tls-cert-file=/etc/kubernetes/pki/apiserver.crt
    - --tls-private-key-file=/etc/kubernetes/pki/apiserver.key

KUBEBREAK_EOF
kubectl config set-context --current --namespace=bench >/dev/null
echo "✔ Ready. Namespace: bench. Read README.md, fix the cluster, then run ./check.sh"
