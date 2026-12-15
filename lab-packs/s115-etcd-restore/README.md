# Restore etcd from the right snapshot

**Track:** CKA · **Level:** Advanced · **Time:** 15 min · **Namespace:** `ops`

At 10:40 someone deleted the namespace `orders` and everything in it. Two snapshots sit in `/backup`: `etcd-0900.db` (before the accident) and `etcd-1100.db` (after it). Restore the **right** one into `/var/lib/etcd-restore`, point the etcd static pod at it, and bring `orders` back.

## Tasks

1. **Restore the snapshot taken BEFORE the deletion into `/var/lib/etcd-restore`** — A restore writes a new data directory; it never changes the running etcd.
2. **Point the etcd static pod at the restored directory** — 
3. **Confirm `orders` is back with its `checkout` Deployment** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `ls -l /backup` shows the snapshot names (HHMM).
2. `etcdctl snapshot status /backup/<file>` shows the revision of each.
3. `etcdctl snapshot restore /backup/etcd-0900.db --data-dir=/var/lib/etcd-restore`
</details>

<details><summary>Task 2 hints</summary>

1. The etcd pod is defined by `/etc/kubernetes/manifests/etcd.yaml`.
2. Change the `hostPath` of the `etcd-data` volume, not the container mountPath.
3. `sed -i 's#path: /var/lib/etcd$#path: /var/lib/etcd-restore#' /etc/kubernetes/manifests/etcd.yaml`
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl get ns`
2. `kubectl get pods -n orders`
3. If it is still missing, check which snapshot you restored and that the manifest changed.
</details>

<details><summary>Solution</summary>

```bash
ls -l /backup
etcdctl snapshot status /backup/etcd-0900.db
etcdctl snapshot restore /backup/etcd-0900.db --data-dir=/var/lib/etcd-restore
sed -i 's#path: /var/lib/etcd$#path: /var/lib/etcd-restore#' /etc/kubernetes/manifests/etcd.yaml
kubectl get pods -n orders
```
</details>
