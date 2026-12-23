# Incident: checkout is down (three faults)

**Track:** CKA, CKAD · **Level:** Expert · **Time:** 25 min · **Namespace:** `store`

The pager says **checkout** is failing in `store`. A release went out an hour ago and a network hardening change went out after it. Customers (pod `web`, label `role=web`) cannot reach `checkout:80`, and the Deployment has no healthy pods. Fix it in the order the evidence leads you, change as little as you can, and do not delete the NetworkPolicy: the `intruder` pod must stay blocked while `web` is allowed.

## Tasks

1. **`checkout` has 2 Ready pods** — 
2. **Service `checkout` selects the pods** — 
3. **`web` can reach `checkout:80` and `intruder` still cannot** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get pods -n store` shows ErrImagePull. `kubectl describe pod` names the tag that does not exist.
2. `kubectl set image deploy/checkout checkout=nginx:1.25 -n store`
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl get endpoints checkout -n store` is empty while pods are Ready: the selector does not match.
2. Compare `kubectl get svc checkout -o wide` with `kubectl get pods --show-labels`.
</details>

<details><summary>Task 3 hints</summary>

1. Pods and endpoints are fine, yet the request times out: a NetworkPolicy selects `checkout` and allows nothing in.
2. Add an ingress rule from `role=web` on TCP 80 to `lockdown`. A rule that allows every pod (`from: [{}]`) would let intruder in too: match the label.
</details>

<details><summary>Solution</summary>

```bash
kubectl get pods -n store
kubectl set image deploy/checkout checkout=nginx:1.25 -n store
kubectl get endpoints checkout -n store
kubectl patch svc checkout -n store -p '{"spec":{"selector":{"app":"checkout"}}}'
kubectl apply -f - <<EOF
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: lockdown
  namespace: store
spec:
  podSelector:
    matchLabels:
      app: checkout
  policyTypes: [Ingress]
  ingress:
  - from:
    - podSelector:
        matchLabels:
          role: web
    ports:
    - protocol: TCP
      port: 80
EOF
kubectl exec -n store web -- wget -qO- -T 2 checkout
```
</details>
