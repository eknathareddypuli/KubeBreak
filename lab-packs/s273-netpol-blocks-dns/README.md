# Locked down and now nothing resolves: egress without DNS

**Track:** CKA, CKS, CKAD · **Level:** Advanced · **Time:** 12 min · **Namespace:** `dnsx`

NetworkPolicy `client-egress` in `dnsx` lets pods labelled `app=client` send traffic only to `app=db` pods on TCP 5432. Since it was applied, the client cannot look up any Service name: DNS queries (port 53 to the DNS pods in `kube-system`) are blocked too. Add the missing egress rule without removing the database rule.

## Tasks

1. **Egress allows DNS (UDP and TCP 53) to `kube-system`** — 
2. **The database rule is still there** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get netpol client-egress -n dnsx -o yaml`
2. Add a second rule with `namespaceSelector` `kubernetes.io/metadata.name: kube-system` and ports 53.
</details>

<details><summary>Task 2 hints</summary>

1. Extend the list; do not replace it.
</details>

<details><summary>Solution</summary>

```bash
kubectl patch netpol client-egress -n dnsx --type=json -p '[{"op":"add","path":"/spec/egress/-","value":{"to":[{"namespaceSelector":{"matchLabels":{"kubernetes.io/metadata.name":"kube-system"}}}],"ports":[{"protocol":"UDP","port":53},{"protocol":"TCP","port":53}]}}]'
```
</details>
