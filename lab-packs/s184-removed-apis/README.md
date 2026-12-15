# Manifests from the old cluster: removed API versions

**Track:** CKAD, CKA · **Level:** Intermediate · **Time:** 15 min · **Namespace:** `api-lab`

Three manifests from a cluster that ran Kubernetes 1.15 sit in `/root/old/`: a Deployment (`extensions/v1beta1`), an Ingress (`networking.k8s.io/v1beta1`) and a CronJob (`batch/v1beta1`). `kubectl apply` rejects them on this cluster. Update the three files in place to the API versions that exist today (and the fields those versions require), then apply them all in `api-lab`.

## Tasks

1. **Update the Deployment manifest and apply it** — 
2. **Update the Ingress manifest and apply it** — 
3. **Update the CronJob manifest and apply it** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl apply -f /root/old/deploy.yaml` shows which version is gone.
2. `apps/v1` needs `spec.selector.matchLabels` that match the template labels.
</details>

<details><summary>Task 2 hints</summary>

1. In `networking.k8s.io/v1`: `backend.service.name` and `backend.service.port.number`, and `pathType: Prefix`.
</details>

<details><summary>Task 3 hints</summary>

1. `batch/v1beta1` was removed; the CronJob lives in `batch/v1`. The fields stay the same.
</details>

<details><summary>Solution</summary>

```bash
cat > /root/old/deploy.yaml <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: shop
  namespace: api-lab
spec:
  replicas: 2
  selector:
    matchLabels:
      app: shop
  template:
    metadata:
      labels:
        app: shop
    spec:
      containers:
      - name: web
        image: nginx:1.25
EOF
kubectl apply -f /root/old/deploy.yaml
cat > /root/old/ingress.yaml <<'EOF'
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: shop
  namespace: api-lab
spec:
  rules:
  - host: shop.example.com
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: shop
            port:
              number: 80
EOF
kubectl apply -f /root/old/ingress.yaml
sed -i 's#batch/v1beta1#batch/v1#' /root/old/cronjob.yaml
kubectl apply -f /root/old/cronjob.yaml
```
</details>
