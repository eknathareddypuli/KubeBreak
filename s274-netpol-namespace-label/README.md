# Works from one namespace, blocked from another: the label is missing

**Track:** CKA, CKS · **Level:** Advanced · **Time:** 10 min · **Namespace:** `api2`

NetworkPolicy `from-web` in `api2` accepts ingress only from namespaces labelled `team=web`. Pods in namespace `web` get timeouts, pods in `ops` (labelled correctly) work. Fix it by labelling namespace `web` with `team=web`. Do not edit or widen the policy.

## Tasks

1. **Namespace `web` carries `team=web`** — 
2. **The policy is unchanged** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl label namespace web team=web`
</details>

<details><summary>Task 2 hints</summary>

1. The fix belongs on the namespace, not in the policy.
</details>

<details><summary>Solution</summary>

```bash
kubectl label namespace web team=web
```
</details>
