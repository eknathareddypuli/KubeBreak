# Chain: reachable from one namespace, not from another

**Track:** CKA, CKS · **Level:** Advanced · **Time:** 15 min · **Namespace:** `back`

Service `api` in `back` must be reachable from the `tester` Pod in `front`, and still blocked for the `intruder` Pod in `other`. Today neither works. A default-deny NetworkPolicy protects `back`, and one allow rule exists. Find out why the allowed namespace is still blocked, and fix it without removing the default-deny.

## Tasks

1. **`tester` in `front` reaches `api.back`** — 
2. **`intruder` in `other` is still blocked** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get networkpolicy allow-front -n back -o yaml`: it allows namespaces labelled `team=frontend`.
2. `kubectl get ns front --show-labels`: the label is missing.
3. `kubectl label ns front team=frontend`
</details>

<details><summary>Task 2 hints</summary>

1. Do not widen the rule. Label only the namespace that should be allowed.
</details>

<details><summary>Solution</summary>

```bash
kubectl label ns front team=frontend
kubectl exec tester -n front -- wget -qO- -T 3 api.back
```
</details>
