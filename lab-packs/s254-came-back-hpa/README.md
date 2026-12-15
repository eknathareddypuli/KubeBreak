# It came back: the autoscaler undoes the manual scale

**Track:** CKA, CKAD · **Level:** Advanced · **Time:** 12 min · **Namespace:** `scale`

Deployment `api` in `scale` runs 2 replicas and a launch is starting: scale it to 6 and make sure all six are Ready.

## Tasks

1. **`api` runs 6 Ready replicas** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl scale deployment/api --replicas=6 -n scale`
</details>

<details><summary>Solution</summary>

```bash
kubectl scale deployment/api --replicas=6 -n scale
```
</details>
