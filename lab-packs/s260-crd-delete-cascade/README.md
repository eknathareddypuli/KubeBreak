# Remove a CRD without losing its data

**Track:** CKA · **Level:** Advanced · **Time:** 10 min · **Namespace:** `default`

CRD `widgets.shop.example.io` is being retired and two Widget objects exist. Deleting a CRD deletes every object of that kind. Save all Widgets as YAML to `/root/widgets-backup.yaml` first, then delete the CRD.

## Tasks

1. **The backup file holds both Widgets** — 
2. **The CRD is deleted** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get widgets -o yaml > /root/widgets-backup.yaml`
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl delete crd widgets.shop.example.io`
</details>

<details><summary>Solution</summary>

```bash
kubectl get widgets -o yaml > /root/widgets-backup.yaml
kubectl delete crd widgets.shop.example.io
```
</details>
