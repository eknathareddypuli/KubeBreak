# Audit policy: the first matching rule wins

**Track:** CKS · **Level:** Advanced · **Time:** 12 min · **Namespace:** `default`

The draft audit policy in `/home/student/audit-policy.yaml` is meant to (1) record nothing for `get` and `list` on `events`, (2) log Secret access at `Metadata` level only, so the secret values never reach the log, (3) log `pods/exec` at `RequestResponse`, and (4) log everything else at `Metadata`. With the rules in their current order, only the last one ever applies. Reorder them; keep all four rules.

## Tasks

1. **Read the draft and find the rule that hides the others** — 
2. **The catch-all `Metadata` rule is last** — 
3. **All four rules are still present, Secrets are not logged above Metadata** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `cat /home/student/audit-policy.yaml`
2. A rule with only `level` and no selectors matches every request.
</details>

<details><summary>Task 2 hints</summary>

1. Move the `- level: Metadata` rule with no resources to the end of the list.
</details>

<details><summary>Task 3 hints</summary>

1. Keep the `None` rule for events, the `RequestResponse` rule for `pods/exec`, and the Secrets rule at `Metadata`.
</details>

<details><summary>Solution</summary>

```bash
cat /home/student/audit-policy.yaml
cat > /home/student/audit-policy.yaml <<EOF
apiVersion: audit.k8s.io/v1
kind: Policy
rules:
- level: None
  verbs: ["get", "list"]
  resources:
  - group: ""
    resources: ["events"]
- level: RequestResponse
  resources:
  - group: ""
    resources: ["pods/exec"]
- level: Metadata
  resources:
  - group: ""
    resources: ["secrets"]
- level: Metadata
EOF
cat /home/student/audit-policy.yaml
```
</details>
