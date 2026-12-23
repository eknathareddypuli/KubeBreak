# A memory-backed emptyDir with no ceiling

**Track:** CKAD, CKA · **Level:** Advanced · **Time:** 10 min · **Namespace:** `cache`

Deployment `scratch` in `cache` keeps temporary files in an `emptyDir` with `medium: Memory`. It has no `sizeLimit` and the container has no memory limit, so a runaway job can eat the node's RAM. Cap the volume at `64Mi` and give the container a memory limit of `256Mi` (request `128Mi`).

## Tasks

1. **The volume is capped at 64Mi** — 
2. **The container requests 128Mi and is limited to 256Mi** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl explain pod.spec.volumes.emptyDir.sizeLimit`
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl set resources deployment/scratch --requests=memory=128Mi --limits=memory=256Mi -n cache`
</details>

<details><summary>Solution</summary>

```bash
kubectl patch deploy scratch -n cache --type=json -p '[{"op":"add","path":"/spec/template/spec/volumes/0/emptyDir/sizeLimit","value":"64Mi"}]'
kubectl set resources deployment/scratch --requests=memory=128Mi --limits=memory=256Mi -n cache
```
</details>
