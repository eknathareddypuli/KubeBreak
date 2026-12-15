# Incident: the reporting tier will not start

**Track:** CKA, CKAD · **Level:** Expert · **Time:** 22 min · **Namespace:** `reports`

`report` in `reports` has one Pending pod: its claim `report-data` asks for a StorageClass that does not exist. Once that is fixed, the container fails to start because it reads `DB_PASSWORD` from Secret `report-db`, key `password`, and the Secret holds the value under a different key. Fix both so `report` is Ready, keeping the Secret's existing value (do not invent a new password).

## Tasks

1. **`report-data` uses the `standard` StorageClass and is Bound** — 
2. **Secret `report-db` has a `password` key with the original value** — 
3. **`report` is Ready** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl describe pvc report-data -n reports`: the event says the class was not found. `kubectl get storageclass`
2. Delete the claim and apply it again with `storageClassName: standard`.
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl describe pod` names the missing key. `kubectl get secret report-db -n reports -o jsonpath='{.data}'` shows `pass`.
2. Recreate the Secret with both keys, or add `password` with the same value. Secret data is base64: `czNjcjN0LXZhbHVl` is the value.
</details>

<details><summary>Task 3 hints</summary>

1. Pods retry on their own; if the pod is stuck, `kubectl rollout restart deploy/report -n reports`.
</details>

<details><summary>Solution</summary>

```bash
kubectl get storageclass
kubectl delete pvc report-data -n reports --wait=false
kubectl apply -f - <<EOF
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: report-data
  namespace: reports
spec:
  storageClassName: standard
  accessModes: [ReadWriteOnce]
  resources:
    requests:
      storage: 1Gi
EOF
kubectl patch secret report-db -n reports -p '{"data":{"password":"czNjcjN0LXZhbHVl"}}'
kubectl rollout restart deploy/report -n reports
kubectl get pods -n reports
```
</details>
