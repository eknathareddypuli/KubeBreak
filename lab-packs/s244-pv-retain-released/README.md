# Keep the data: Retain, Released and re-bind a PV

**Track:** CKA · **Level:** Advanced · **Time:** 12 min · **Namespace:** `ledger`

PersistentVolume `ledger-pv` holds the accounting database. It uses reclaim policy **Delete**, and the team wants to delete the claim `pgdata` to rebuild the app. That would destroy the volume. Switch the policy so the data survives, delete the claim, then make the same volume usable again through a new claim `pgdata-restored` (do not create a new volume).

## Tasks

1. **The PV keeps its data when the claim goes (Retain)** — 
2. **The old claim is gone and the volume is still there** — 
3. **A new claim `pgdata-restored` is Bound to `ledger-pv`** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get pv ledger-pv -o yaml`: find the reclaim policy.
2. `kubectl patch pv ledger-pv -p ...` sets `spec.persistentVolumeReclaimPolicy`.
3. Do this first, then delete the claim.
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl delete pvc pgdata -n ledger`
2. `kubectl get pv`: status is now Released.
</details>

<details><summary>Task 3 hints</summary>

1. A Released PV still points at the old claim: `kubectl patch pv ledger-pv -p '{"spec":{"claimRef":null}}'`
2. Create a PVC with `storageClassName: manual`, 1Gi, ReadWriteOnce and `volumeName: ledger-pv`.
3. `kubectl get pv,pvc -n ledger`
</details>

<details><summary>Solution</summary>

```bash
kubectl patch pv ledger-pv -p '{"spec":{"persistentVolumeReclaimPolicy":"Retain"}}'
kubectl delete pvc pgdata -n ledger
kubectl patch pv ledger-pv -p '{"spec":{"claimRef":null}}'
kubectl apply -f - <<EOF
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: pgdata-restored
  namespace: ledger
spec:
  storageClassName: manual
  volumeName: ledger-pv
  accessModes: ["ReadWriteOnce"]
  resources:
    requests:
      storage: 1Gi
EOF
```
</details>
