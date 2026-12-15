# Read-only root filesystem: nginx crashes at start

**Track:** CKS, CKAD · **Level:** Intermediate · **Time:** 15 min · **Namespace:** `rofs-lab`

Deployment `site` in `rofs-lab` was hardened with `readOnlyRootFilesystem: true`, and now its pods are in CrashLoopBackOff. Save the failing container's log to `/root/rofs.log`, then fix the Deployment so the pods run while the root filesystem stays **read-only**. Give the container writable `emptyDir` volumes only where nginx writes: `/var/cache/nginx` and `/var/run`.

## Tasks

1. **Save the crash log to `/root/rofs.log`** — 
2. **Pods run with a read-only root and two writable volumes** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl logs <pod> -n rofs-lab` (add `--previous` if the container has already restarted).
2. The log names a directory that is a read-only file system.
</details>

<details><summary>Task 2 hints</summary>

1. Add two `emptyDir` volumes and mount them at `/var/cache/nginx` and `/var/run` in the container.
2. `kubectl edit deploy site -n rofs-lab`
</details>

<details><summary>Solution</summary>

```bash
kubectl get pods -n rofs-lab
kubectl logs $(kubectl get pods -n rofs-lab -o jsonpath='{.items[0].metadata.name}') -n rofs-lab > /root/rofs.log
kubectl patch deploy site -n rofs-lab --type=json -p '[{"op":"add","path":"/spec/template/spec/volumes","value":[{"name":"cache","emptyDir":{}},{"name":"run","emptyDir":{}}]},{"op":"add","path":"/spec/template/spec/containers/0/volumeMounts","value":[{"name":"cache","mountPath":"/var/cache/nginx"},{"name":"run","mountPath":"/var/run"}]}]'
kubectl rollout status deploy/site -n rofs-lab
```
</details>
