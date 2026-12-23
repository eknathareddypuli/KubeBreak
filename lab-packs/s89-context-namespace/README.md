# Set up kubeconfig contexts for two environments

**Track:** CKA, CKAD · **Level:** Beginner · **Time:** 8 min · **Namespace:** `default`

You work on `staging-app` and `prod-app`. Create two contexts, `staging` and `prod`, each pinned to its namespace, so you never have to type `-n` (and never hit the wrong one). Then scale `api` in staging to 3 using the staging context.

## Tasks

1. **Context `staging` → namespace staging-app** — 
2. **Context `prod` → namespace prod-app** — 
3. **Scale staging api to 3 (no -n), prod untouched** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl config get-contexts`
2. `kubectl config set-context staging --cluster=kubebreak --user=dev --namespace=staging-app`
</details>

<details><summary>Task 2 hints</summary>

1. Same command with `prod` and `prod-app`.
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl config use-context staging`
2. `kubectl scale deploy api --replicas=3`
3. Confirm: `kubectl config current-context`
</details>

<details><summary>Solution</summary>

```bash
kubectl config get-contexts
kubectl config set-context staging --cluster=kubebreak --user=dev --namespace=staging-app
kubectl config set-context prod --cluster=kubebreak --user=dev --namespace=prod-app
kubectl config use-context staging
kubectl config current-context
kubectl scale deploy api --replicas=3
kubectl get pods
```
</details>
