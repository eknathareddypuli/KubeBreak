# Symptom set: three CreateContainerConfigError pods, three different causes

**Track:** CKA, CKAD · **Level:** Intermediate · **Time:** 15 min · **Namespace:** `triage-k`

Three Deployments in `triage-k` (`front`, `jobs` and `mail`, one pod each) sit in `CreateContainerConfigError`. One refers to a ConfigMap that does not exist, one asks for a key that its Secret does not hold, and one has both objects right but a typo in the key name. The Events say which is which. Get all three Ready without changing the Deployments' purpose: fix the objects or the references.

## Tasks

1. **`front` is Ready** — 
2. **`jobs` is Ready** — 
3. **`mail` is Ready** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. "configmap \"front-config\" not found". Create the ConfigMap with at least one key.
</details>

<details><summary>Task 2 hints</summary>

1. The Secret exists but has `TOKEN`, not `API_KEY`. The Deployment asks for `API_KEY`.
2. Add the key `API_KEY` to the Secret (keep `TOKEN`).
</details>

<details><summary>Task 3 hints</summary>

1. The ConfigMap key is `smtp_host` in lower case; the Deployment asks for `SMTP_HOST`. Keys are case sensitive.
2. Change the reference in the Deployment to the key that exists.
</details>

<details><summary>Solution</summary>

```bash
kubectl get pods -n triage-k
kubectl create configmap front-config -n triage-k --from-literal=MODE=prod
kubectl create secret generic jobs-secret -n triage-k --from-literal=TOKEN=abc123 --from-literal=API_KEY=demo-key --dry-run=client -o yaml | kubectl apply -f -
kubectl patch deploy mail -n triage-k --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/env/0/valueFrom/configMapKeyRef/key","value":"smtp_host"}]'
kubectl get pods -n triage-k
```
</details>
