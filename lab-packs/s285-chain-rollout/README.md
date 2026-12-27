# Chain: a rollout that fails three different ways

**Track:** CKA, CKAD · **Level:** Intermediate · **Time:** 15 min · **Namespace:** `launch`

Deployment `api` in `launch` was updated and now has no ready Pods. Each time you fix what you see, a different problem shows up. Read the Pod state each time (`ImagePullBackOff`, `CreateContainerConfigError`, `Pending`) and fix the cause, not the symptom. Get 2 Ready Pods.

## Tasks

1. **The image tag exists** — 
2. **The ConfigMap has the key the Pod asks for** — 
3. **The CPU request fits a node** — 
4. **Two Pods are Ready** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl describe pod -n launch` shows "manifest ... not found".
2. `kubectl set image deploy/api api=nginx:1.25 -n launch`
</details>

<details><summary>Task 2 hints</summary>

1. "couldn't find key LEVEL in ConfigMap launch/api-config".
2. Add the key: `kubectl patch cm api-config -n launch -p '{"data":{"LEVEL":"info"}}'`. Editing the Deployment to ask for `MODE` also fixes it, but then the app gets a different setting.
</details>

<details><summary>Task 3 hints</summary>

1. Pods are Pending: "Insufficient cpu".
2. `kubectl set resources deploy/api -n launch --requests=cpu=100m`
</details>

<details><summary>Task 4 hints</summary>

1. `kubectl rollout status deploy/api -n launch`
2. `kubectl get pods -n launch`
</details>

<details><summary>Solution</summary>

```bash
kubectl set image deploy/api api=nginx:1.25 -n launch
kubectl patch cm api-config -n launch -p '{"data":{"LEVEL":"info"}}'
kubectl set resources deploy/api -n launch --requests=cpu=100m
kubectl rollout status deploy/api -n launch
```
</details>
