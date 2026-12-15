# ErrImageNeverPull: the image is not on the node

**Track:** CKAD · **Level:** Beginner · **Time:** 8 min · **Namespace:** `pull-lab`

Deployment `reporter` in `pull-lab` uses image `reporter:2.0` and `imagePullPolicy: Never`. Its pod stays at `ErrImageNeverPull`. The image is published in the registry, not preloaded on the nodes. Make the pods start, keeping the image `reporter:2.0`.

## Tasks

1. **Read the event that explains the status** — 
2. **The pod runs with a policy that can pull** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl describe pod -n pull-lab` shows `ErrImageNeverPull` and a message about the pull policy.
</details>

<details><summary>Task 2 hints</summary>

1. Set `imagePullPolicy` to `IfNotPresent`.
2. `kubectl patch deploy reporter -n pull-lab ...` or `kubectl edit`.
</details>

<details><summary>Solution</summary>

```bash
kubectl get pods -n pull-lab
kubectl describe pods -n pull-lab
kubectl patch deploy reporter -n pull-lab -p '{"spec":{"template":{"spec":{"containers":[{"name":"reporter","imagePullPolicy":"IfNotPresent"}]}}}}'
kubectl rollout status deploy/reporter -n pull-lab
```
</details>
