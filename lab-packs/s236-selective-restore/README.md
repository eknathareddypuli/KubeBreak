# Restore the one deleted object from last night's backup, not all of them

**Track:** CKA · **Level:** Advanced · **Time:** 15 min · **Namespace:** `ledger`

Someone deleted Deployment `api` in `ledger` by mistake. Last night's backup is `/root/backup/ledger.yaml` (a ConfigMap `settings`, the Deployment `api` and its Service). Since the backup, the live ConfigMap `settings` was changed on purpose to `MODE: new`. Bring `api` back and make `tester` reach `api:80`, without putting the old ConfigMap value back.

## Tasks

1. **`api` is Ready again with 2 replicas** — 
2. **The live ConfigMap `settings` still says `MODE: new`** — 
3. **`tester` reaches `api:80`** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `cat /root/backup/ledger.yaml` shows three objects; only one is missing from the cluster.
2. `kubectl get all,cm -n ledger` shows what exists now.
3. `kubectl create -f /root/backup/ledger.yaml` creates the missing Deployment and reports AlreadyExists for the others.
</details>

<details><summary>Task 2 hints</summary>

1. Do not `apply` the whole file: it carries `MODE: old`.
</details>

<details><summary>Task 3 hints</summary>

1. The Service survived; it needs pods behind it.
</details>

<details><summary>Solution</summary>

```bash
cat /root/backup/ledger.yaml
kubectl get all,cm -n ledger
kubectl create -f /root/backup/ledger.yaml
kubectl rollout status deploy/api -n ledger
kubectl get cm settings -n ledger -o jsonpath="{.data.MODE}"
```
</details>
