# HPA wants 6 replicas, the quota allows 4

**Track:** CKA, CKAD · **Level:** Advanced · **Time:** 10 min · **Namespace:** `team`

The HPA for `web` asks for at least 6 replicas, but only 4 pods exist and the ReplicaSet reports `exceeded quota`. Autoscaling cannot beat a ResourceQuota. Raise the **quota** — do not weaken the HPA.

## Tasks

1. **Find the blocker** — 
2. **Raise the pod quota to at least 10** — 
3. **HPA untouched, 6 pods Ready, no quota errors** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get events -n team --sort-by=.lastTimestamp`
2. `kubectl describe rs -n team`
3. `kubectl describe quota -n team`
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl patch resourcequota team-budget -n team -p '{"spec":{"hard":{"pods":"12"}}}'`
</details>

<details><summary>Task 3 hints</summary>

1. Do not lower `minReplicas` or `maxReplicas`.
</details>

<details><summary>Solution</summary>

```bash
kubectl describe quota -n team
kubectl patch resourcequota team-budget -n team -p '{"spec":{"hard":{"pods":"12"}}}'
kubectl get pods -n team
```
</details>
