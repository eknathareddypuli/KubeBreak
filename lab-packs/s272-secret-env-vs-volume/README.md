# Rotated the Secret, nothing changed: env versus volume, and a newline

**Track:** CKAD, CKS · **Level:** Advanced · **Time:** 12 min · **Namespace:** `creds`

Deployment `billing` in `creds` reads `API_TOKEN` from Secret `token` through an environment variable, so rotating the Secret never reaches running pods. Mount the Secret as a volume at `/etc/token` instead (remove the env var). Also the Secret value `value` contains a trailing newline (`YWJjCg==`) and logins fail: recreate it so the value is exactly `abc`.

## Tasks

1. **The Secret holds exactly `abc` (no newline)** — 
2. **The Deployment mounts the Secret at `/etc/token` and has no `API_TOKEN` env var** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl create secret generic token --from-literal=value=abc --dry-run=client -o yaml -n creds | kubectl apply -n creds -f -`
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl edit deploy billing -n creds`
2. Add a `secret` volume and a `volumeMount`, delete the `env` block.
</details>

<details><summary>Solution</summary>

```bash
kubectl create secret generic token --from-literal=value=abc --dry-run=client -o yaml -n creds | kubectl apply -n creds -f -
kubectl patch deploy billing -n creds --type=json -p '[{"op":"remove","path":"/spec/template/spec/containers/0/env"},{"op":"add","path":"/spec/template/spec/containers/0/volumeMounts","value":[{"name":"tok","mountPath":"/etc/token"}]},{"op":"add","path":"/spec/template/spec/volumes","value":[{"name":"tok","secret":{"secretName":"token"}}]}]'
```
</details>
