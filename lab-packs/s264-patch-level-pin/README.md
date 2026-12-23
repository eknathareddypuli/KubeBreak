# Floating tag: two nodes, two builds

**Track:** CKAD, CKS · **Level:** Intermediate · **Time:** 8 min · **Namespace:** `tags`

Deployment `site` in `tags` uses the floating tag `nginx:stable` with `imagePullPolicy: IfNotPresent`. Nodes that pulled it on different days now run different builds, and a rollback does not restore the old one. Pin the image to the exact patch release `nginx:1.25.3` and keep `IfNotPresent` (safe for a pinned tag).

## Tasks

1. **Image is `nginx:1.25.3` with `IfNotPresent`, and the pods are Ready** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl set image deployment/site site=nginx:1.25.3 -n tags`
</details>

<details><summary>Solution</summary>

```bash
kubectl set image deployment/site site=nginx:1.25.3 -n tags
```
</details>
