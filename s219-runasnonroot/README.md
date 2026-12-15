# Pod refuses to start: runAsNonRoot with an image that runs as root

**Track:** CKAD, CKS · **Level:** Intermediate · **Time:** 10 min · **Namespace:** `hardened`

The `web` Deployment in `hardened` was given `runAsNonRoot: true` by the platform team and now its pod sits in `CreateContainerConfigError`. The policy must stay: the container must not run as UID 0. Make the pod start with a numeric non-root user and drop all Linux capabilities.

## Tasks

1. **Read the error** — 
2. **Pod spec keeps `runAsNonRoot: true` and sets a numeric `runAsUser`** — 
3. **Container drops all capabilities and the pod is Ready** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get pods -n hardened`, then `kubectl describe pod -n hardened -l app=web` or `kubectl get events -n hardened`.
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl patch deploy web -n hardened -p '{"spec":{"template":{"spec":{"securityContext":{"runAsUser":10001}}}}}'`
</details>

<details><summary>Task 3 hints</summary>

1. Container securityContext: `capabilities: {drop: ["ALL"]}`. Patch the container by name.
</details>

<details><summary>Solution</summary>

```bash
kubectl get events -n hardened
kubectl patch deploy web -n hardened -p '{"spec":{"template":{"spec":{"securityContext":{"runAsNonRoot":true,"runAsUser":10001},"containers":[{"name":"web","securityContext":{"capabilities":{"drop":["ALL"]}}}]}}}}'
kubectl get pods -n hardened
```
</details>
