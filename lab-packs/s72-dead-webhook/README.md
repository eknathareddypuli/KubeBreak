# Pods will not create: dead admission webhook

**Track:** CKA, CKAD · **Level:** Advanced · **Time:** 12 min · **Namespace:** `shop`

After a node upgrade the `web` Deployment in `shop` cannot create pods. Events say `failed calling webhook`. The policy webhook's backend is down and its `failurePolicy` is `Fail`, so every pod create is rejected. Restore service without deleting the policy.

## Tasks

1. **Find why pods are rejected** — 
2. **Restore the webhook backend** — 
3. **web pods Ready, policy still enforced** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get events -n shop --sort-by=.lastTimestamp`
2. `kubectl describe rs -n shop`
3. The webhook Service `policy-hook` in `policy` has no endpoints.
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl get deploy,endpoints -n policy`
2. `kubectl scale deploy policy-hook -n policy --replicas=1`
3. Its own namespace is exempt via the `policy-hook=skip` label, otherwise it could never start.
</details>

<details><summary>Task 3 hints</summary>

1. The ReplicaSet retries on its own.
2. `kubectl get pods -n shop`
3. Do not delete `policy-guard` just to get unblocked.
</details>

<details><summary>Solution</summary>

```bash
kubectl get events -n shop
kubectl get endpoints -n policy
kubectl scale deploy policy-hook -n policy --replicas=1
kubectl get pods -n shop
```
</details>
