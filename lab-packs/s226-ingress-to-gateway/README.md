# Migrate an Ingress to the Gateway API

**Track:** CKA · **Level:** Advanced · **Time:** 15 min · **Namespace:** `mig`

Ingress `site` in `mig` sends host `site.example.com`, path prefix `/shop` to Service `shop` (port 80) and every other path to Service `landing` (port 80). Replace it with a Gateway `edge` (class `nginx`, HTTP listener on port 80) and one HTTPRoute `site` that routes the same way, then remove the Ingress.

## Tasks

1. **Gateway `edge` exists with an HTTP listener on port 80** — 
2. **HTTPRoute `site` attaches to `edge` for the host** — 
3. **`/shop` goes to `shop` and everything else to `landing`** — 
4. **The old Ingress is gone** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `gatewayClassName: nginx`, listener `protocol: HTTP`, `port: 80`.
</details>

<details><summary>Task 2 hints</summary>

1. `parentRefs: [{name: edge}]` and `hostnames: ["site.example.com"]`.
</details>

<details><summary>Task 3 hints</summary>

1. A PathPrefix match on `/shop` in the first rule, a PathPrefix `/` in the second.
</details>

<details><summary>Task 4 hints</summary>

1. `kubectl delete ingress site -n mig` once the route is in place.
</details>

<details><summary>Solution</summary>

```bash
kubectl get ingress site -n mig -o yaml
kubectl apply -f - <<EOF
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata:
  name: edge
  namespace: mig
spec:
  gatewayClassName: nginx
  listeners:
  - name: http
    port: 80
    protocol: HTTP
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: site
  namespace: mig
spec:
  parentRefs:
  - name: edge
  hostnames: ["site.example.com"]
  rules:
  - matches:
    - path:
        type: PathPrefix
        value: /shop
    backendRefs:
    - name: shop
      port: 80
  - matches:
    - path:
        type: PathPrefix
        value: /
    backendRefs:
    - name: landing
      port: 80
EOF
kubectl delete ingress site -n mig
```
</details>
