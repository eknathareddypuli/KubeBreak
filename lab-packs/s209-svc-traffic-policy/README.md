# Service: keep client IPs and sticky sessions

**Track:** CKA, CKAD · **Level:** Intermediate · **Time:** 12 min · **Namespace:** `edge-svc`

Deployment `api` in `edge-svc` serves 3 replicas. The platform team wants the Service `api` reachable on node port 30090, the original client IP preserved for the pods, and each client to keep hitting the same pod for an hour. The manifest in `/root/api/svc.yaml` already holds the node port and policy fields, but `kubectl apply` is refused. Make the Service match the requirements.

## Tasks

1. **Read why the manifest is refused** — 
2. **`api` is a NodePort on 30090** — 
3. **Client IP preserved and one-hour sticky sessions** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl apply -f /root/api/svc.yaml` and read which field is invalid and why.
</details>

<details><summary>Task 2 hints</summary>

1. Change `type` to `NodePort` in the file (it already carries `nodePort: 30090`).
2. `kubectl edit` of the file with a text editor, or `sed`.
</details>

<details><summary>Task 3 hints</summary>

1. `externalTrafficPolicy: Local` keeps the client address; `sessionAffinity: ClientIP` with `timeoutSeconds: 3600` pins clients.
2. Apply the corrected file.
</details>

<details><summary>Solution</summary>

```bash
sed -i 's/type: ClusterIP/type: NodePort/' /root/api/svc.yaml
kubectl apply -f /root/api/svc.yaml
kubectl get svc api -n edge-svc
```
</details>
