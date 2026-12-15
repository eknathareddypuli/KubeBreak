# It came back: the release job re-applies the bad image

**Track:** CKA, CKAD · **Level:** Advanced · **Time:** 15 min · **Namespace:** `rel`

Deployment `orders` in `rel` runs `nginx:1.255`, a tag that does not exist. Get it healthy.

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

1. `kubectl get pods -n rel`: ErrImagePull.
2. `kubectl set image deployment/orders orders=nginx:1.25 -n rel`
</details>

<details><summary>Solution</summary>

```bash
kubectl set image deployment/orders orders=nginx:1.25 -n rel
```
</details>
