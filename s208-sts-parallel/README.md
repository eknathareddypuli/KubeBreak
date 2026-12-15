# StatefulSet: one broken pod blocks the other two

**Track:** CKA · **Level:** Advanced · **Time:** 15 min · **Namespace:** `sts-lab`

StatefulSet `cache` in `sts-lab` should run 3 replicas, but only `cache-0` exists and it cannot pull its image (`redis:badtag`). The other two pods are never created because the default policy starts pods one at a time and waits for each to be Ready. Fix the image, then make the three pods start independently by setting `podManagementPolicy: Parallel`. The field cannot be changed on a live StatefulSet, and the data volumes must survive. The corrected manifest is in `/root/cache/sts.yaml`.

## Tasks

1. **Find out why only `cache-0` exists** — 
2. **`cache` uses `podManagementPolicy: Parallel` and image `redis:7-alpine`** — 
3. **Three pods Running and all three claims still exist** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get pods -n sts-lab` and `kubectl describe pod cache-0 -n sts-lab`.
2. With the default `OrderedReady` policy, pod 1 is not created until pod 0 is Running and Ready.
</details>

<details><summary>Task 2 hints</summary>

1. Applying the file over the live StatefulSet is refused: the field is immutable.
2. `kubectl delete sts cache -n sts-lab --cascade=orphan`, fix the image in `/root/cache/sts.yaml`, then `kubectl apply -f /root/cache/sts.yaml`.
</details>

<details><summary>Task 3 hints</summary>

1. The orphaned pod `cache-0` is fixed by deleting it once so the controller recreates it from the new template.
2. `kubectl get pvc -n sts-lab` should list `data-cache-0`, `data-cache-1` and `data-cache-2`.
</details>

<details><summary>Solution</summary>

```bash
kubectl get pods -n sts-lab
kubectl delete sts cache -n sts-lab --cascade=orphan
sed -i 's#redis:badtag#redis:7-alpine#' /root/cache/sts.yaml
kubectl apply -f /root/cache/sts.yaml
kubectl delete pod cache-0 -n sts-lab
kubectl get pods -n sts-lab
```
</details>
