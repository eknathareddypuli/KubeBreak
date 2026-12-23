# Game day (CKS): four hardening gaps in one namespace

**Track:** CKS · **Level:** Expert · **Time:** 30 min · **Namespace:** `ledger`

Namespace `ledger` enforces the `restricted` Pod Security level, yet it has four gaps. Deployment `books` (1 pod) never gets a pod. The ServiceAccount `default` can administer the cluster. Pods in the namespace accept traffic from anywhere. And Deployment `audit-job` runs `nginx:latest`. Close all four: pods Ready, no admin rights for `default`, ingress denied unless allowed, and an exact image tag. Treat it as a timed drill: 30 minutes.

## Tasks

1. **`books` pod Ready under `restricted`** — 
2. **ServiceAccount `default` has no admin rights in `ledger`** — 
3. **NetworkPolicy `default-deny` denies all ingress** — 
4. **`audit-job` uses an exact tag and is Ready** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl describe rs -n ledger` lists every violation.
2. Pod and container `securityContext`: runAsNonRoot, a numeric runAsUser, allowPrivilegeEscalation false, drop ALL, seccompProfile RuntimeDefault.
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl auth can-i --list --as system:serviceaccount:ledger:default -n ledger`
2. Delete the binding that grants it `admin`.
</details>

<details><summary>Task 3 hints</summary>

1. A policy with an empty podSelector and policyTypes `Ingress` and no rules.
</details>

<details><summary>Task 4 hints</summary>

1. Use `nginx:1.25`.
</details>

<details><summary>Solution</summary>

```bash
kubectl describe rs -n ledger
kubectl patch deploy books -n ledger -p '{"spec":{"template":{"spec":{"securityContext":{"runAsNonRoot":true,"runAsUser":10001,"seccompProfile":{"type":"RuntimeDefault"}},"containers":[{"name":"books","securityContext":{"allowPrivilegeEscalation":false,"capabilities":{"drop":["ALL"]}}}]}}}}'
kubectl delete rolebinding default-admin -n ledger
kubectl apply -f - <<EOF
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny
  namespace: ledger
spec:
  podSelector: {}
  policyTypes: [Ingress]
EOF
kubectl set image deploy/audit-job audit-job=nginx:1.25 -n ledger
kubectl get pods -n ledger
```
</details>
