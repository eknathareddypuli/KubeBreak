# RBAC: a team lead may create bindings, but only for one role

> **Partly simulator-based.** This lab uses things a plain kind cluster cannot reproduce (node shell access, control-plane faults, or host files). Setup creates what it can; checks marked `simulator-only` always pass here, so rely on the task text and your own `kubectl` verification. Host files are written under `$HOME/`.

**Track:** CKA, CKS · **Level:** Advanced · **Time:** 15 min · **Namespace:** `rbac-lab`

In `rbac-lab` the user `team-lead` may create RoleBindings (ClusterRole `lead-role`, bound to them in this namespace) and read pods. They tried to create the RoleBinding `intern-view` (ClusterRole `view`, user `intern`) while acting as themselves with `--as team-lead`, and the API server refused it. The lead should be able to hand out the built-in `view` role in this namespace, and nothing else: not `admin`, and not the right to bypass the check. Then the binding must exist.

## Tasks

1. **See the refusal as `team-lead`** — 
2. **`lead-role` may bind `view` only** — 
3. **The RoleBinding `intern-view` exists, created as `team-lead`** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. Run the create command from the story with `--as team-lead`.
2. Read the sentence about permissions "not currently held".
</details>

<details><summary>Task 2 hints</summary>

1. Add a rule: apiGroup `rbac.authorization.k8s.io`, resource `clusterroles`, verb `bind`, `resourceNames: ["view"]`.
2. `kubectl patch clusterrole lead-role --type=json -p '[{"op":"add","path":"/rules/-","value":{...}}]'` or `kubectl edit clusterrole lead-role`.
</details>

<details><summary>Task 3 hints</summary>

1. Repeat the create command with `--as team-lead`; it now succeeds.
</details>

<details><summary>Solution</summary>

```bash
kubectl create rolebinding intern-view -n rbac-lab --clusterrole=view --user=intern --as team-lead
kubectl patch clusterrole lead-role --type=json -p '[{"op":"add","path":"/rules/-","value":{"apiGroups":["rbac.authorization.k8s.io"],"resources":["clusterroles"],"verbs":["bind"],"resourceNames":["view"]}}]'
kubectl create rolebinding intern-view -n rbac-lab --clusterrole=view --user=intern --as team-lead
kubectl get rolebinding -n rbac-lab
```
</details>
