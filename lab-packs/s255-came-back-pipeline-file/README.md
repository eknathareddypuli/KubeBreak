# It came back: the pipeline re-applies the stale manifest

**Track:** CKAD, CKA · **Level:** Advanced · **Time:** 12 min · **Namespace:** `pipe`

Deployment `orders` in `pipe` is stuck on a bad image (`nginx:1.255`). Fix the live Deployment so both replicas are Ready.

## Tasks

1. **`orders` is Ready** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl set image deployment/orders orders=nginx:1.25 -n pipe`
</details>

<details><summary>Solution</summary>

```bash
kubectl set image deployment/orders orders=nginx:1.25 -n pipe
```
</details>
