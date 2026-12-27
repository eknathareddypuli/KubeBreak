# Storage: a claim with no class and no default

**Track:** CKA · **Level:** Intermediate · **Time:** 10 min · **Namespace:** `cache`

Claim `cache-data` in `cache` does not name a StorageClass and stays Pending: "no persistent volumes available for this claim and no storage class is set". The cluster has the class `standard`, but nobody marked it as the default. Fix the cluster so this claim (and others like it) binds, without recreating the claim, and get Pod `cache` running.

## Tasks

1. **`standard` is the default StorageClass** — 
2. **The claim is Bound and the Pod is Running** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get storageclass` shows no "(default)".
2. `kubectl patch sc standard -p '{"metadata":{"annotations":{"storageclass.kubernetes.io/is-default-class":"true"}}}'`
</details>

<details><summary>Task 2 hints</summary>

1. Give the control loop a moment: `kubectl get pvc,pod -n cache`.
</details>

<details><summary>Solution</summary>

```bash
kubectl patch sc standard -p '{"metadata":{"annotations":{"storageclass.kubernetes.io/is-default-class":"true"}}}'
kubectl get pvc,pod -n cache
```
</details>
