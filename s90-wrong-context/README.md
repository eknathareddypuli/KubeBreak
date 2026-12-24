# Delete the staging job — not the production one

**Track:** CKA, CKAD · **Level:** Intermediate · **Time:** 8 min · **Namespace:** `default`

Both environments have a deployment called `batch-import`. Your shell is currently on the **prod** context. Remove `batch-import` from **staging** only. (If you delete prod's, use **Reset lab** and try again — this is exactly how real outages start.)

## Tasks

1. **Check where you are** — 
2. **Delete batch-import in staging** — 
3. **Production untouched** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl config current-context`
2. `kubectl config get-contexts`
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl --context staging delete deploy batch-import`
2. or `kubectl config use-context staging` first.
</details>

<details><summary>Task 3 hints</summary>

1. prod `batch-import` and `api` must still be running.
</details>

<details><summary>Solution</summary>

```bash
kubectl config current-context
kubectl --context staging delete deploy batch-import
kubectl get deploy -n prod-app
```
</details>
