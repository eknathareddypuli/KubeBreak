# Run untrusted code in a sandbox: RuntimeClass

**Track:** CKS · **Level:** Advanced · **Time:** 10 min · **Namespace:** `untrusted`

The `upload-scan` Deployment already asks for `runtimeClassName: gvisor`, but its pods are stuck in `ContainerCreating`. Create the missing RuntimeClass (handler `runsc`), then make the `thumbnailer` Deployment use the same sandbox.

## Tasks

1. **Create RuntimeClass `gvisor` with handler `runsc`** — 
2. **`upload-scan` pods are Ready in the sandbox** — 
3. **`thumbnailer` runs in the same sandbox** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl describe pod -n untrusted`: the event names the missing class.
2. RuntimeClass is cluster-scoped, group `node.k8s.io/v1`.
3. `handler: runsc`
</details>

<details><summary>Task 2 hints</summary>

1. Once the class exists the kubelet can create the sandbox.
2. `kubectl get pods -n untrusted`
3. Check the pod spec: `kubectl get pod <pod> -o jsonpath="{.spec.runtimeClassName}"`.
</details>

<details><summary>Task 3 hints</summary>

1. Add `runtimeClassName: gvisor` to its pod template.
2. `kubectl patch deploy thumbnailer -n untrusted --type=merge -p '{"spec":{"template":{"spec":{"runtimeClassName":"gvisor"}}}}'`
3. Its pods restart with the new template.
</details>

<details><summary>Solution</summary>

```bash
kubectl apply -f - <<'EOF'
apiVersion: node.k8s.io/v1
kind: RuntimeClass
metadata:
  name: gvisor
handler: runsc
EOF
kubectl get pods -n untrusted
kubectl patch deployment thumbnailer -n untrusted --type=merge -p '{"spec":{"template":{"spec":{"runtimeClassName":"gvisor"}}}}'
kubectl rollout status deployment/thumbnailer -n untrusted
```
</details>
