# `kubectl top` says "Metrics API not available"

**Track:** CKA, CKAD · **Level:** Intermediate · **Time:** 10 min · **Namespace:** `kube-system`

`kubectl top nodes` fails with `error: Metrics API not available`, and the HPA in the cluster shows `<unknown>` targets. Find why `metrics-server` is not serving, fix it, and save the output of `kubectl top nodes` to `/root/nodes-usage.txt`.

## Tasks

1. **Find out why metrics-server is not Ready and fix it** — 
2. **Save the node usage to `/root/nodes-usage.txt`** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get pods -n kube-system -l k8s-app=metrics-server`
2. `kubectl describe pod` shows the pull error; the tag does not exist (the previous release was `v0.7.1`).
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl top nodes > /root/nodes-usage.txt`
</details>

<details><summary>Solution</summary>

```bash
kubectl get pods -n kube-system -l k8s-app=metrics-server
kubectl set image deploy/metrics-server metrics-server=registry.k8s.io/metrics-server/metrics-server:v0.7.1 -n kube-system
kubectl rollout status deploy/metrics-server -n kube-system
kubectl top nodes > /root/nodes-usage.txt
```
</details>
