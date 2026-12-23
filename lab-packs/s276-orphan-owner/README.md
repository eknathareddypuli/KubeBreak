# Pods return after delete: find the owner and retire the workload

**Track:** CKAD, CKA · **Level:** Beginner · **Time:** 8 min · **Namespace:** `retire`

The `old-api` workload in `retire` is being decommissioned. Someone ran `kubectl delete pod` on its pods, and new ones keep appearing. Find what owns them (`ownerReferences` or the generated name) and delete the owner so the pods go away for good. Keep Service `old-api` for now.

## Tasks

1. **The Deployment and its pods are gone** — 
2. **Service `old-api` is still there** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get pod -n retire -o jsonpath="{.items[0].metadata.ownerReferences[0].name}"` leads to the ReplicaSet; `kubectl get rs -n retire -o yaml` shows its owner.
</details>

<details><summary>Task 2 hints</summary>

1. Only the workload is retired for now.
</details>

<details><summary>Solution</summary>

```bash
kubectl get pod -n retire -o jsonpath="{.items[0].metadata.ownerReferences[0].name}"
kubectl delete deployment old-api -n retire
```
</details>
