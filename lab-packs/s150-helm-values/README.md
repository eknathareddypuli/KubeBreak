# Helm: install with a values file, then upgrade without losing it

**Track:** CKAD, CKA · **Level:** Intermediate · **Time:** 12 min · **Namespace:** `store`

Install the `kd/web` chart as release `shop` into a new namespace `store` using `/home/student/values-prod.yaml` (3 replicas, NodePort service). Then bump only the image tag to `1.26` without losing the values you installed with. The chart names its Deployment `<release>-web`, so here it is `shop-web`.

## Tasks

1. **Release `shop` runs 3 replicas behind a NodePort Service in `store`** — 
2. **Upgrade to image tag `1.26`, keeping replicas and service type** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `helm repo add kd https://charts.kubedrill.example` first.
2. `helm install shop kd/web -n store --create-namespace -f /home/student/values-prod.yaml`
3. `helm list -n store` and `kubectl get deploy,svc -n store`.
</details>

<details><summary>Task 2 hints</summary>

1. `helm get values shop -n store` shows what you installed with.
2. `helm upgrade shop kd/web -n store --reuse-values --set image.tag=1.26`
3. Check that replicas are still 3.
</details>

<details><summary>Solution</summary>

```bash
helm repo add kd https://charts.kubedrill.example
helm install shop kd/web -n store --create-namespace -f /home/student/values-prod.yaml
helm upgrade shop kd/web -n store --reuse-values --set image.tag=1.26
helm history shop -n store
```
</details>
