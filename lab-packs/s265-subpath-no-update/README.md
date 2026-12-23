# The ConfigMap changed but the app still sees the old file

**Track:** CKAD, CKA · **Level:** Advanced · **Time:** 10 min · **Namespace:** `conf`

Deployment `web` in `conf` mounts ConfigMap `site` as a single file with `subPath: app.conf`. Edits to the ConfigMap never reach the running pods: files mounted with `subPath` are copied once and not refreshed. Mount the ConfigMap as a directory at `/etc/site` (no `subPath`) instead.

## Tasks

1. **The mount is the whole ConfigMap at `/etc/site` with no `subPath`** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl edit deploy web -n conf`: change `mountPath` and delete `subPath`.
</details>

<details><summary>Solution</summary>

```bash
kubectl patch deploy web -n conf --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/volumeMounts/0","value":{"name":"cfg","mountPath":"/etc/site"}}]'
```
</details>
