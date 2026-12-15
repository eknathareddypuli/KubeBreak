# Incident: the night deploy that stalled

**Track:** CKA, CKAD · **Level:** Expert · **Time:** 25 min · **Namespace:** `night`

`api` in `night` runs 3 replicas on `nginx:1.24`. A deploy to `nginx:1.99-bad` stalled with a pod in ImagePullBackOff. The namespace quota allows 4 pods, so the rollout cannot surge past it. Bring service back first (roll back), record why, then ship the **good** upgrade to `nginx:1.26` with all 3 pods Ready and the `deploy` rollout complete. Do not raise the quota.

## Tasks

1. **The bad rollout is rolled back and 3 pods are Ready** — 
2. **`api` runs `nginx:1.26` with exactly 3 Ready pods** — 
3. **The change is recorded on the Deployment** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl rollout history deployment/api -n night`
2. `kubectl rollout undo deployment/api -n night`
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl set image deployment/api api=nginx:1.26 -n night`, then `kubectl rollout status`.
2. The quota allows 4 pods, so a surge of one pod fits.
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl annotate deployment/api -n night kubernetes.io/change-cause="upgrade to nginx:1.26 after rolling back nginx:1.99-bad"`
2. It shows in `kubectl rollout history` for whoever is on call next.
</details>

<details><summary>Solution</summary>

```bash
kubectl rollout history deployment/api -n night
kubectl rollout undo deployment/api -n night
kubectl set image deployment/api api=nginx:1.26 -n night
kubectl rollout status deployment/api -n night
kubectl annotate deployment/api -n night kubernetes.io/change-cause="upgrade to nginx:1.26 after rolling back nginx:1.99-bad" --overwrite
```
</details>
