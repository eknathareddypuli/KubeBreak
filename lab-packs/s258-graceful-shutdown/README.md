# Deploys drop requests: give pods time to drain

**Track:** CKAD · **Level:** Advanced · **Time:** 10 min · **Namespace:** `ship`

Every rollout of `api` in `ship` drops a few in-flight requests. The pod template sets `terminationGracePeriodSeconds: 0`, so the container is killed at once, and nothing delays the stop while the Service removes the pod. Allow 30 seconds to terminate and add a `preStop` hook that sleeps 10 seconds.

## Tasks

1. **Grace period is 30 seconds** — 
2. **A `preStop` exec hook sleeps 10 seconds** — 
3. **Both replicas are Ready after the change** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl explain pod.spec.terminationGracePeriodSeconds`
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl explain pod.spec.containers.lifecycle.preStop`
2. Command `["sh","-c","sleep 10"]`.
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl rollout status deployment/api -n ship`
</details>

<details><summary>Solution</summary>

```bash
kubectl patch deploy api -n ship --type=json -p '[{"op":"replace","path":"/spec/template/spec/terminationGracePeriodSeconds","value":30},{"op":"add","path":"/spec/template/spec/containers/0/lifecycle","value":{"preStop":{"exec":{"command":["sh","-c","sleep 10"]}}}}]'
kubectl rollout status deployment/api -n ship
```
</details>
