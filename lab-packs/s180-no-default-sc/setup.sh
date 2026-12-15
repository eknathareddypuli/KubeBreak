#!/usr/bin/env bash
# KubeDrill lab pack: A PVC without a class stays Pending: no default StorageClass (s180-no-default-sc)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: A PVC without a class stays Pending: no default StorageClass"
kubectl create namespace sc-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: kube-system

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: sc-lab

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: standard
provisioner: rancher.io/local-path
volumeBindingMode: WaitForFirstConsumer

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: fast
provisioner: rancher.io/local-path
volumeBindingMode: WaitForFirstConsumer

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: data
  namespace: sc-lab
spec:
  accessModes: [ReadWriteOnce]
  resources:
    requests:
      storage: 1Gi

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: app
  namespace: sc-lab
  labels:
    app: app
spec:
  containers:
  - name: c
    image: nginx:1.25
    volumeMounts:
    - name: d
      mountPath: /data
  volumes:
  - name: d
    persistentVolumeClaim:
      claimName: data

KUBEDRILL_EOF
kubectl annotate sc standard storageclass.kubernetes.io/is-default-class-
cat > '/etc/kubernetes/pki/ca.crt' <<'KUBEDRILL_EOF'
x
KUBEDRILL_EOF
cat > '/etc/kubernetes/pki/ca.key' <<'KUBEDRILL_EOF'
x
KUBEDRILL_EOF
cat > '/etc/kubernetes/pki/sa.key' <<'KUBEDRILL_EOF'
x
KUBEDRILL_EOF
cat > '/etc/kubernetes/pki/sa.pub' <<'KUBEDRILL_EOF'
x
KUBEDRILL_EOF
cat > '/etc/kubernetes/pki/apiserver.crt' <<'KUBEDRILL_EOF'
x
KUBEDRILL_EOF
cat > '/etc/kubernetes/pki/apiserver.key' <<'KUBEDRILL_EOF'
x
KUBEDRILL_EOF
cat > '/etc/kubernetes/pki/apiserver-etcd-client.crt' <<'KUBEDRILL_EOF'
x
KUBEDRILL_EOF
cat > '/etc/kubernetes/pki/apiserver-etcd-client.key' <<'KUBEDRILL_EOF'
x
KUBEDRILL_EOF
cat > '/etc/kubernetes/pki/apiserver-kubelet-client.crt' <<'KUBEDRILL_EOF'
x
KUBEDRILL_EOF
cat > '/etc/kubernetes/pki/apiserver-kubelet-client.key' <<'KUBEDRILL_EOF'
x
KUBEDRILL_EOF
cat > '/etc/kubernetes/pki/etcd/ca.crt' <<'KUBEDRILL_EOF'
x
KUBEDRILL_EOF
cat > '/etc/kubernetes/scheduler.conf' <<'KUBEDRILL_EOF'
x
KUBEDRILL_EOF
cat > '/etc/kubernetes/controller-manager.conf' <<'KUBEDRILL_EOF'
x
KUBEDRILL_EOF
cat > '/etc/kubernetes/manifests/kube-scheduler.yaml' <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: kube-scheduler
  namespace: kube-system
  labels:
    component: kube-scheduler
    tier: control-plane
spec:
  containers:
  - name: kube-scheduler
    image: registry.k8s.io/kube-scheduler:v1.31.0
    command:
    - kube-scheduler
    - --authentication-kubeconfig=/etc/kubernetes/scheduler.conf
    - --authorization-kubeconfig=/etc/kubernetes/scheduler.conf
    - --bind-address=127.0.0.1
    - --kubeconfig=/etc/kubernetes/scheduler.conf
    - --leader-elect=true

KUBEDRILL_EOF
cat > '/etc/kubernetes/manifests/kube-controller-manager.yaml' <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: kube-controller-manager
  namespace: kube-system
  labels:
    component: kube-controller-manager
    tier: control-plane
spec:
  containers:
  - name: kube-controller-manager
    image: registry.k8s.io/kube-controller-manager:v1.31.0
    command:
    - kube-controller-manager
    - --allocate-node-cidrs=true
    - --authentication-kubeconfig=/etc/kubernetes/controller-manager.conf
    - --authorization-kubeconfig=/etc/kubernetes/controller-manager.conf
    - --bind-address=127.0.0.1
    - --client-ca-file=/etc/kubernetes/pki/ca.crt
    - --cluster-cidr=10.244.0.0/16
    - --cluster-signing-cert-file=/etc/kubernetes/pki/ca.crt
    - --cluster-signing-key-file=/etc/kubernetes/pki/ca.key
    - --controllers=*,bootstrapsigner,tokencleaner
    - --kubeconfig=/etc/kubernetes/controller-manager.conf
    - --leader-elect=true
    - --root-ca-file=/etc/kubernetes/pki/ca.crt
    - --service-account-private-key-file=/etc/kubernetes/pki/sa.key
    - --service-cluster-ip-range=10.96.0.0/12
    - --use-service-account-credentials=true

KUBEDRILL_EOF
cat > '/etc/kubernetes/manifests/kube-apiserver.yaml' <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: kube-apiserver
  namespace: kube-system
  labels:
    component: kube-apiserver
    tier: control-plane
spec:
  containers:
  - name: kube-apiserver
    image: registry.k8s.io/kube-apiserver:v1.31.0
    command:
    - kube-apiserver
    - --advertise-address=10.0.0.10
    - --allow-privileged=true
    - --authorization-mode=Node,RBAC
    - --client-ca-file=/etc/kubernetes/pki/ca.crt
    - --enable-admission-plugins=NodeRestriction
    - --etcd-cafile=/etc/kubernetes/pki/etcd/ca.crt
    - --etcd-certfile=/etc/kubernetes/pki/apiserver-etcd-client.crt
    - --etcd-keyfile=/etc/kubernetes/pki/apiserver-etcd-client.key
    - --etcd-servers=https://127.0.0.1:2379
    - --kubelet-client-certificate=/etc/kubernetes/pki/apiserver-kubelet-client.crt
    - --kubelet-client-key=/etc/kubernetes/pki/apiserver-kubelet-client.key
    - --secure-port=6443
    - --service-account-issuer=https://kubernetes.default.svc.cluster.local
    - --service-account-key-file=/etc/kubernetes/pki/sa.pub
    - --service-account-signing-key-file=/etc/kubernetes/pki/sa.key
    - --service-cluster-ip-range=10.96.0.0/12
    - --tls-cert-file=/etc/kubernetes/pki/apiserver.crt
    - --tls-private-key-file=/etc/kubernetes/pki/apiserver.key

KUBEDRILL_EOF
cat > '/etc/kubernetes/manifests/etcd.yaml' <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: etcd
  namespace: kube-system
  labels:
    component: etcd
    tier: control-plane
spec:
  containers:
  - name: etcd
    image: registry.k8s.io/etcd:v1.31.0
    command:
    - etcd
    - --listen-client-urls=https://127.0.0.1:2379
    - --advertise-client-urls=https://127.0.0.1:2379
    - --data-dir=/var/lib/etcd

KUBEDRILL_EOF
kubectl config set-context --current --namespace=sc-lab >/dev/null
echo "✔ Ready. Namespace: sc-lab. Read README.md, fix the cluster, then run ./check.sh"
