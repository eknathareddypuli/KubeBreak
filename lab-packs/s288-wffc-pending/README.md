# Storage: a claim that is Pending and not broken

**Track:** CKA · **Level:** Beginner · **Time:** 8 min · **Namespace:** `data`

PVC `reports` in `data` has been Pending for an hour and a colleague wants to delete and recreate it. Read the event first. Then make the claim Bound by doing what it is waiting for: Pod `reporter` (label `app=reporter`, image `nginx:1.25`) must mount it at `/data`.

## Tasks

1. **The claim is Bound** — 
2. **`reporter` is Running with the claim mounted at `/data`** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl describe pvc reports -n data`: "waiting for first consumer to be created before binding".
2. The claim needs a Pod that uses it.
</details>

<details><summary>Task 2 hints</summary>

1. Write a Pod with `volumes: - name: d  persistentVolumeClaim: {claimName: reports}` and `volumeMounts: - {name: d, mountPath: /data}`.
</details>

<details><summary>Solution</summary>

```bash
kubectl apply -f - <<EOF
apiVersion: v1
kind: Pod
metadata:
  name: reporter
  namespace: data
  labels:
    app: reporter
spec:
  containers:
  - name: reporter
    image: nginx:1.25
    volumeMounts:
    - name: d
      mountPath: /data
  volumes:
  - name: d
    persistentVolumeClaim:
      claimName: reports
EOF
```
</details>
