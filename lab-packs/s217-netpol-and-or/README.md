# NetworkPolicy: two selectors in one peer, not two peers

**Track:** CKA, CKAD, CKS · **Level:** Advanced · **Time:** 15 min · **Namespace:** `vault`

Only the backup job may read the `store` Service in `vault`: a pod labelled `role=backup` that runs in the `ops` namespace. The policy `store-in` was written for that, yet `scratch` (also in `ops`, role `scratch`) and `rogue` (in `vault` itself, role `backup`) can both reach the store. Change the policy so that only `backup` in `ops` gets through.

## Tasks

1. **Read the policy and test from the three pods** — 
2. **`backup` in `ops` still reaches the store** — 
3. **`scratch` in `ops` is refused** — 
4. **`rogue` in `vault` is refused** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get netpol store-in -n vault -o yaml`
2. `kubectl exec -n ops scratch -- wget -qO- -T 2 store.vault` shows the over-allow.
</details>

<details><summary>Task 2 hints</summary>

1. The `from` entry must still select namespace `team=ops`.
</details>

<details><summary>Task 3 hints</summary>

1. A namespaceSelector alone admits every pod of that namespace. Put the podSelector in the same list item.
</details>

<details><summary>Task 4 hints</summary>

1. A separate `- podSelector` item admits pods with that label from the policy's own namespace.
</details>

<details><summary>Solution</summary>

```bash
kubectl get netpol store-in -n vault -o yaml
kubectl apply -f - <<EOF
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: store-in
  namespace: vault
spec:
  podSelector:
    matchLabels:
      app: store
  policyTypes: [Ingress]
  ingress:
  - from:
    - namespaceSelector:
        matchLabels:
          team: ops
      podSelector:
        matchLabels:
          role: backup
    ports:
    - protocol: TCP
      port: 80
EOF
kubectl exec -n ops scratch -- wget -qO- -T 2 store.vault
```
</details>
