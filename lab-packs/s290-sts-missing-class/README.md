# Storage: StatefulSet claims name a class that does not exist

**Track:** CKA · **Level:** Intermediate · **Time:** 12 min · **Namespace:** `db`

StatefulSet `kv` in `db` has 1 replica, and `kv-0` is Pending because its claim `data-kv-0` asks for StorageClass `fast`, which does not exist. Unlike a lone Pod, you cannot just change the claim: `volumeClaimTemplates` of a StatefulSet cannot be edited. Fix it from the other side so `kv-0` becomes Ready.

## Tasks

1. **A StorageClass named `fast` exists** — 
2. **`kv-0` is Ready and its claim is Bound** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get pvc -n db` and `kubectl describe pvc data-kv-0 -n db`: class "fast" not found.
2. Create one that provisions with the local-path provisioner (like `standard`): `kubectl get sc standard -o yaml` to copy from.
</details>

<details><summary>Task 2 hints</summary>

1. Wait a moment after creating the class: the claim retries on its own.
</details>

<details><summary>Solution</summary>

```bash
kubectl apply -f - <<EOF
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: fast
provisioner: rancher.io/local-path
volumeBindingMode: Immediate
reclaimPolicy: Delete
EOF
kubectl get pvc,pod -n db
```
</details>
