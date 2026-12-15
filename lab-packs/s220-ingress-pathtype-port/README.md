# Ingress: /api/v1 returns 404 and / returns 503

**Track:** CKA, CKAD · **Level:** Intermediate · **Time:** 12 min · **Namespace:** `shop`

Ingress `store` in `shop` (class `nginx`, host `store.local`) is meant to send `/api` and everything below it (`/api/v1/orders`) to Service `api` on port 80, and every other path to Service `web` on port 80. Today `/api/v1/orders` answers 404 and `/` answers 503. Fix the Ingress in place; do not change the Services.

## Tasks

1. **Compare the Ingress with the Services** — 
2. **`/api` matches by prefix** — 
3. **Both backends use port 80** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get ingress store -n shop -o yaml` and `kubectl get svc -n shop`.
2. Exact matches only the path `/api` itself.
</details>

<details><summary>Task 2 hints</summary>

1. `pathType: Prefix` matches the path and everything below it, split on `/`.
</details>

<details><summary>Task 3 hints</summary>

1. The Service `web` exposes port 80, not 8080.
2. `kubectl edit ingress store -n shop` or apply a corrected manifest.
</details>

<details><summary>Solution</summary>

```bash
kubectl get ingress store -n shop -o yaml
kubectl apply -f - <<EOF
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: store
  namespace: shop
spec:
  ingressClassName: nginx
  rules:
  - host: store.local
    http:
      paths:
      - path: /api
        pathType: Prefix
        backend:
          service:
            name: api
            port:
              number: 80
      - path: /
        pathType: Prefix
        backend:
          service:
            name: web
            port:
              number: 80
EOF
```
</details>
