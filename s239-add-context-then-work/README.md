# Add a context, then do three jobs in three clusters

**Track:** CKA, CKAD · **Level:** Intermediate · **Time:** 15 min · **Namespace:** `default`

Your kubeconfig has contexts `dev` and `staging`; the `prod` context does not exist yet. **A:** add context `prod` (cluster `kubedrill`, user `ops`, namespace `payments`). **B:** in `prod`, scale Deployment `api` to 3. **C:** in `staging`, create ConfigMap `banner` with `TEXT=freeze`. End on `dev`. Do not use `-n`: the contexts carry the namespace. (In the simulator the three "clusters" are three namespaces.)

## Tasks

1. **Context `prod` exists with namespace `payments`** — 
2. **In `prod`, `api` has 3 replicas** — 
3. **In `staging`, ConfigMap `banner` has `TEXT=freeze`** — 
4. **You end on `dev`** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl config set-context prod --cluster=kubedrill --user=ops --namespace=payments`
2. `kubectl config get-contexts` to check.
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl config use-context prod`, then `kubectl scale deploy api --replicas=3`.
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl config use-context staging`
2. `kubectl create configmap banner --from-literal=TEXT=freeze`
</details>

<details><summary>Task 4 hints</summary>

1. `kubectl config use-context dev`
</details>

<details><summary>Solution</summary>

```bash
kubectl config get-contexts
kubectl config set-context prod --cluster=kubedrill --user=ops --namespace=payments
kubectl config use-context prod
kubectl config current-context
kubectl scale deploy api --replicas=3
kubectl config use-context staging
kubectl create configmap banner --from-literal=TEXT=freeze
kubectl config use-context dev
kubectl config current-context
```
</details>
