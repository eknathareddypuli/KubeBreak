# The Job exists but never runs: suspended

**Track:** CKAD · **Level:** Beginner · **Time:** 8 min · **Namespace:** `jobs-lab`

The pipeline created Job `nightly-report` in `jobs-lab` an hour ago. `kubectl get jobs` shows `0/1` and no pod ever appeared. Nothing is wrong with the image or the command. Make the Job run to completion, without recreating it (its history and name must stay).

## Tasks

1. **Find why no pod was created** — 
2. **The Job is released and completes** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl describe job nightly-report -n jobs-lab` and look at its status and conditions.
</details>

<details><summary>Task 2 hints</summary>

1. Set `spec.suspend` to `false`: `kubectl patch job ... -p '{"spec":{"suspend":false}}'`.
</details>

<details><summary>Solution</summary>

```bash
kubectl get jobs -n jobs-lab
kubectl describe job nightly-report -n jobs-lab
kubectl patch job nightly-report -n jobs-lab -p '{"spec":{"suspend":false}}'
kubectl get jobs -n jobs-lab
```
</details>
