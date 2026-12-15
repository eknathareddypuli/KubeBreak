# Symptom set: three pods Pending, three different causes

**Track:** CKA · **Level:** Intermediate · **Time:** 15 min · **Namespace:** `triage-p`

Three Deployments in `triage-p` (`ledger`, `mailer` and `render`, one pod each) all show `Pending`. They look identical in `kubectl get pods`, but each is stuck for a different reason, and the scheduler says which in the Events of each pod. Get all three Ready. Do not delete the Deployments.

## Tasks

1. **`ledger` is Ready** — 
2. **`mailer` is Ready** — 
3. **`render` is Ready and still uses `render-data`** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl describe pod -l app=ledger -n triage-p`: the event names a node selector that no node satisfies.
2. Either label a node or remove the selector. The selector is the mistake here: the nodes are fine.
</details>

<details><summary>Task 2 hints</summary>

1. The event says "Insufficient memory": the request is far above any node.
2. Request 64Mi instead of 64Gi.
</details>

<details><summary>Task 3 hints</summary>

1. The pod waits for an unbound claim. `kubectl get pvc -n triage-p` and `kubectl get storageclass`.
2. The claim names a StorageClass that does not exist. A claim's class cannot be edited, so recreate the claim with the default class, keeping the name.
</details>

<details><summary>Solution</summary>

```bash
kubectl get pods -n triage-p
kubectl patch deploy ledger -n triage-p --type=json -p '[{"op":"remove","path":"/spec/template/spec/nodeSelector"}]'
kubectl patch deploy mailer -n triage-p --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/resources/requests/memory","value":"64Mi"}]'
kubectl delete pvc render-data -n triage-p --wait=false
printf 'apiVersion: v1\nkind: PersistentVolumeClaim\nmetadata:\n  name: render-data\n  namespace: triage-p\nspec:\n  accessModes: [ReadWriteOnce]\n  resources:\n    requests:\n      storage: 1Gi\n' | kubectl apply -f -
kubectl get pods -n triage-p
```
</details>
