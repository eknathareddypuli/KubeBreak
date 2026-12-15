# Namespace stuck in Terminating

**Track:** CKA, CKAD · **Level:** Intermediate · **Time:** 10 min · **Namespace:** `legacy`

Someone ran `kubectl delete ns legacy` an hour ago. It still shows Terminating. An old controller that owned a finalizer was uninstalled, so nothing will ever clear it. Find what is holding the namespace and free it — without touching `keep`.

## Tasks

1. **Find what blocks the namespace** — Read the namespace conditions. The check only confirms `keep` is still intact.
2. **Clear the finalizer on the ConfigMap** — 
3. **Namespace gone, keep untouched** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get ns legacy -o yaml` — read `status.conditions`.
2. Look for `NamespaceFinalizersRemaining`.
3. `kubectl get all,cm -n legacy`
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl patch cm stuck -n legacy --type=merge -p '{"metadata":{"finalizers":null}}'`
2. Only remove a finalizer when its owner is gone.
3. `kubectl get cm stuck -n legacy -o yaml`
</details>

<details><summary>Task 3 hints</summary>

1. Once the last object goes, the namespace finishes deleting.
2. `kubectl get ns`
3. Never patch `keep`.
</details>

<details><summary>Solution</summary>

```bash
kubectl get ns legacy -o yaml
kubectl get cm -n legacy
kubectl patch cm stuck -n legacy --type=merge -p '{"metadata":{"finalizers":null}}'
kubectl get ns
```
</details>
