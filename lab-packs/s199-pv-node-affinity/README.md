# Volume node affinity conflict: the disk is on a different node

**Track:** CKA · **Level:** Advanced · **Time:** 15 min · **Namespace:** `pvaff-lab`

In `pvaff-lab` the Pod `db` mounts the claim `db-data`, bound to the local PersistentVolume `db-pv` (`/mnt/disks/db`). The pod is Pending. The disk is physically attached to `worker2`, but the manifests in `/root/db/` were written with a typo in the PV's node affinity. Fix the typo in `/root/db/pv.yaml` and bring the pod up on `worker2`.

## Tasks

1. **Read why the pod is Pending** — 
2. **The PV targets `worker2`** — 
3. **Pod `db` Running on `worker2` with the claim Bound** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl describe pod db -n pvaff-lab` or the namespace events.
2. The message names a conflict between the volume and the nodes.
</details>

<details><summary>Task 2 hints</summary>

1. Fix the hostname in `/root/db/pv.yaml`, then recreate: pod, claim and volume are deleted first because the bound volume's affinity cannot be changed in place.
2. `kubectl delete -f /root/db/pod.yaml -f /root/db/pvc.yaml -f /root/db/pv.yaml`, then apply the three files again in order.
</details>

<details><summary>Task 3 hints</summary>

1. Apply the PV first, then the claim, then the pod.
</details>

<details><summary>Solution</summary>

```bash
kubectl describe pod db -n pvaff-lab
kubectl delete -f /root/db/pod.yaml -f /root/db/pvc.yaml -f /root/db/pv.yaml
sed -i 's/worker9/worker2/' /root/db/pv.yaml
kubectl apply -f /root/db/pv.yaml
kubectl apply -f /root/db/pvc.yaml
kubectl apply -f /root/db/pod.yaml
kubectl get pod db -n pvaff-lab -o wide
```
</details>
