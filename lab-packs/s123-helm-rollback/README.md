# Helm: roll back a bad upgrade, then upgrade safely

> **Partly simulator-based.** This lab uses things a plain kind cluster cannot reproduce (node shell access, control-plane faults, or host files). Setup creates what it can; checks marked `simulator-only` always pass here, so rely on the task text and your own `kubectl` verification. Host files are written under `$HOME/`.

**Track:** CKAD · **Level:** Intermediate · **Time:** 15 min · **Namespace:** `shop-h`

Release `shop` (chart `kd/web`) runs 2 replicas in `shop-h`. Revision 2 set `image.tag=9.99` and the new pods cannot start. Use **Helm** (not `kubectl set image`) to roll back, then upgrade to `image.tag=1.26` **keeping the 2 replicas**.

## Tasks

1. **Roll the release back with Helm** — 
2. **No pod is failing any more** — 
3. **Upgrade to `image.tag=1.26` and keep 2 replicas** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `helm history shop -n shop-h` lists the revisions and their status.
2. `helm rollback shop 1 -n shop-h`
3. A rollback creates a NEW revision (3) that copies revision 1.
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl get pods -n shop-h`
2. A broken ReplicaSet leaves an ImagePullBackOff pod until the rollout settles.
3. `kubectl rollout status deploy/shop-web -n shop-h`
</details>

<details><summary>Task 3 hints</summary>

1. `helm show values kd/web` lists the keys.
2. `helm upgrade shop kd/web -n shop-h --reuse-values --set image.tag=1.26`
3. Without `--reuse-values` the replica count falls back to the chart default of 1.
</details>

<details><summary>Solution</summary>

```bash
helm history shop -n shop-h
helm rollback shop 1 -n shop-h
helm upgrade shop kd/web -n shop-h --reuse-values --set image.tag=1.26
kubectl get pods -n shop-h
```
</details>
