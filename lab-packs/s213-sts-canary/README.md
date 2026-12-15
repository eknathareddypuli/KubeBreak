# StatefulSet canary: update only the last pod

**Track:** CKA · **Level:** Advanced · **Time:** 15 min · **Namespace:** `canary-lab`

StatefulSet `web` in `canary-lab` runs four pods on `nginx:1.25`. Release `nginx:1.27-alpine` as a canary: only `web-3` may run the new image; `web-0`, `web-1` and `web-2` must keep `nginx:1.25` until the canary is approved. All four pods stay Ready.

## Tasks

1. **Partition 3 and the new image in the StatefulSet** — 
2. **Only `web-3` runs the new image** — 
3. **The three older pods unchanged and everything Ready** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `spec.updateStrategy.rollingUpdate.partition` is the first ordinal that is updated; pods below it are left alone.
2. One `kubectl patch` can change the partition and the image together.
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl get pods -n canary-lab -o custom-columns=N:.metadata.name,I:.spec.containers[0].image`
2. `kubectl rollout status sts/web -n canary-lab` says the partitioned roll out is complete.
</details>

<details><summary>Task 3 hints</summary>

1. `web-0` and `web-1` must still be on 1.25.
</details>

<details><summary>Solution</summary>

```bash
kubectl patch sts web -n canary-lab --type=merge -p '{"spec":{"updateStrategy":{"type":"RollingUpdate","rollingUpdate":{"partition":3}},"template":{"spec":{"containers":[{"name":"web","image":"nginx:1.27-alpine"}]}}}}'
kubectl rollout status sts/web -n canary-lab
kubectl get pods -n canary-lab -o wide
```
</details>
