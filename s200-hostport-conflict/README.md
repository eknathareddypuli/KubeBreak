# hostPort: only two of four replicas can ever run

**Track:** CKA, CKAD · **Level:** Intermediate · **Time:** 12 min · **Namespace:** `edge-lab`

Deployment `edge` in `edge-lab` runs 4 replicas, each asking for `hostPort: 8080`. Two pods are Running and two are Pending with a message about free ports. A node can give a host port to only one pod, and there are two worker nodes. All four replicas must run. Remove the `hostPort` and publish the app through a **NodePort** Service named `edge` (port 80, nodePort `30080`) instead.

## Tasks

1. **Find the scheduling message for the Pending pods** — 
2. **Four replicas Running without a `hostPort`** — 
3. **Service `edge` is a NodePort on 30080** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl describe pod <pending pod> -n edge-lab` or the namespace events.
2. It says a node did not have free ports for the requested pod ports.
</details>

<details><summary>Task 2 hints</summary>

1. Remove `hostPort` from the container port (keep `containerPort: 80`).
2. `kubectl edit deploy edge -n edge-lab`
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl expose deploy edge --type=NodePort --port=80 -n edge-lab`, then set the nodePort, or write the Service YAML.
</details>

<details><summary>Solution</summary>

```bash
kubectl get pods -n edge-lab -o wide
kubectl patch deploy edge -n edge-lab --type=json -p '[{"op":"remove","path":"/spec/template/spec/containers/0/ports/0/hostPort"}]'
kubectl rollout status deploy/edge -n edge-lab
kubectl apply -f - <<'EOF'
apiVersion: v1
kind: Service
metadata:
  name: edge
  namespace: edge-lab
spec:
  type: NodePort
  selector:
    app: edge
  ports:
  - port: 80
    targetPort: 80
    nodePort: 30080
EOF
```
</details>
