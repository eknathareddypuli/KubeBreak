# Legacy master label: Pending after a cluster rebuild

**Track:** CKA · **Level:** Intermediate · **Time:** 10 min · **Namespace:** `legacy`

Deployment `batch-runner` in `legacy` must run on the control-plane node (it reads static pod manifests). It was written years ago with the node selector `node-role.kubernetes.io/master`, and since the rebuild its pod stays Pending. Make it run on `cp1` without touching the node.

## Tasks

1. **The selector uses the current label name** — 
2. **The pod tolerates the control-plane taint and runs on cp1** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl describe pod -n legacy`: FailedScheduling names the selector.
2. `kubectl get nodes --show-labels`: the label is `node-role.kubernetes.io/control-plane`.
</details>

<details><summary>Task 2 hints</summary>

1. After the selector is right the event changes: a taint is not tolerated.
2. Add a toleration for key `node-role.kubernetes.io/control-plane`, effect NoSchedule (operator Exists).
3. `kubectl get pods -n legacy -o wide`
</details>

<details><summary>Solution</summary>

```bash
kubectl patch deploy batch-runner -n legacy --type=json -p '[{"op":"replace","path":"/spec/template/spec/nodeSelector","value":{"node-role.kubernetes.io/control-plane":""}},{"op":"add","path":"/spec/template/spec/tolerations","value":[{"key":"node-role.kubernetes.io/control-plane","operator":"Exists","effect":"NoSchedule"}]}]'
kubectl get pods -n legacy -o wide
```
</details>
