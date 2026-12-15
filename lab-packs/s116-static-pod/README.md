# Static pods: fix it in the manifest, not with kubectl

**Track:** CKA · **Level:** Intermediate · **Time:** 10 min · **Namespace:** `ops`

The kubelet on `cp1` runs two static pods from `/etc/kubernetes/manifests`: `log-agent` is in ImagePullBackOff, and a retired `legacy-cron` still runs. `kubectl delete pod` brings both straight back. Fix `log-agent` (valid image, memory limit `64Mi`) and remove `legacy-cron` for good.

## Tasks

1. **Get the `log-agent` static pod Running** — 
2. **Give it a memory limit of 64Mi through the manifest** — 
3. **Remove `legacy-cron` permanently** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get pods -n ops`: the mirror pods end in `-cp1`.
2. The `kubernetes.io/config.mirror` annotation shows the manifest path.
3. Edit the file: the image tag `1.255` does not exist.
</details>

<details><summary>Task 2 hints</summary>

1. Add `resources.limits.memory: 64Mi` to the container in `log-agent.yaml`.
2. The kubelet notices the change and recreates the pod.
3. `kubectl get pod log-agent-cp1 -n ops -o jsonpath="{.spec.containers[0].resources}"`
</details>

<details><summary>Task 3 hints</summary>

1. Try `kubectl delete pod legacy-cron-cp1 -n ops` and watch it return.
2. A static pod exists as long as its file does.
3. `rm /etc/kubernetes/manifests/legacy-cron.yaml`
</details>

<details><summary>Solution</summary>

```bash
ls /etc/kubernetes/manifests
cat > /etc/kubernetes/manifests/log-agent.yaml <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: log-agent
  namespace: ops
  labels:
    app: log-agent
spec:
  containers:
  - name: agent
    image: nginx:1.25
    resources:
      limits:
        memory: 64Mi
EOF
rm /etc/kubernetes/manifests/legacy-cron.yaml
kubectl get pods -n ops
```
</details>
