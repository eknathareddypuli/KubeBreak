# Policy engine: which of these Pods would the policy block?

**Track:** CKS · **Level:** Intermediate · **Time:** 8 min · **Namespace:** `default`

A Kyverno-style `ClusterPolicy` is saved at `/home/student/policy/require-team-label.yaml`. Three Pod manifests are in `/home/student/pods/`. Read the policy, then write the **names of the Pods that the policy would reject** into `/home/student/blocked.txt`, one per line. Do not apply anything.

## Tasks

1. **`blocked.txt` names exactly `pod-b` and `pod-c`** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `cat /home/student/policy/require-team-label.yaml`
2. The pattern wants a non-empty `team` label.
3. `grep -A3 labels /home/student/pods/*.yaml`
</details>

<details><summary>Solution</summary>

```bash
printf "pod-b\npod-c\n" > /home/student/blocked.txt
```
</details>
