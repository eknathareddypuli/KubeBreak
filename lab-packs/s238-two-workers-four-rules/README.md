# Two workers, one taint, one rule too strict: get everything running

**Track:** CKA · **Level:** Advanced · **Time:** 20 min · **Namespace:** `fleet`

Node `worker2` carries the taint `team=data:NoSchedule` on purpose and must keep it. In `fleet`, the DaemonSet `agent` should run on both workers but is missing on `worker2`, and Deployment `web` (4 replicas) has a required pod anti-affinity by hostname, so only two pods can ever run and two stay Pending. Get `agent` onto both workers and `web` to four Ready pods, keeping the taint.

## Tasks

1. **`agent` runs on both workers** — 
2. **`web` has four Ready pods** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get ds agent -n fleet` shows DESIRED below the worker count: the pods skip the tainted node.
2. Add a toleration for `team=data:NoSchedule` to the DaemonSet pod template.
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl describe pod` on a Pending one: "didn't match pod anti-affinity rules".
2. Replace the required rule with a preferred one (weight 100), or remove the rule.
</details>

<details><summary>Solution</summary>

```bash
kubectl get ds agent -n fleet
kubectl get pods -n fleet -o wide
kubectl patch ds agent -n fleet --type=json -p '[{"op":"add","path":"/spec/template/spec/tolerations","value":[{"key":"team","operator":"Equal","value":"data","effect":"NoSchedule"}]}]'
kubectl patch deploy web -n fleet --type=json -p '[{"op":"replace","path":"/spec/template/spec/affinity","value":{"podAntiAffinity":{"preferredDuringSchedulingIgnoredDuringExecution":[{"weight":100,"podAffinityTerm":{"labelSelector":{"matchLabels":{"app":"web"}},"topologyKey":"kubernetes.io/hostname"}}]}}}]'
kubectl get pods -n fleet -o wide
```
</details>
