# Replace a long-lived token Secret with a projected token

**Track:** CKA, CKAD, CKS · **Level:** Advanced · **Time:** 12 min · **Namespace:** `ci`

Deployment `deployer` in `ci` mounts a Secret `ci-token` that someone removed from the cluster (long-lived ServiceAccount token Secrets are no longer created automatically). The pod cannot start. Do **not** recreate a token Secret. Mount a short-lived token with a projected volume instead: volume `api-token`, path `token`, expiry 3600 seconds.

## Tasks

1. **The volume is a projected ServiceAccount token (path `token`, 3600 s)** — 
2. **The pod is Ready and no token Secret exists** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl explain pod.spec.volumes.projected.sources.serviceAccountToken`
2. Replace the whole volume; a volume has one source type.
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl get pods -n ci`
2. No Secret may be created to make this work.
</details>

<details><summary>Solution</summary>

```bash
kubectl patch deploy deployer -n ci --type=json -p '[{"op":"replace","path":"/spec/template/spec/volumes","value":[{"name":"api-token","projected":{"sources":[{"serviceAccountToken":{"path":"token","expirationSeconds":3600}}]}}]}]'
kubectl get pods -n ci
```
</details>
