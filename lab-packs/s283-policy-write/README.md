# Policy engine: write a policy that blocks the latest tag

**Track:** CKS · **Level:** Intermediate · **Time:** 12 min · **Namespace:** `default`

Write a Kyverno-style `ClusterPolicy` named `disallow-latest-tag` at `/home/student/disallow-latest.yaml`. It must be in **Enforce** mode, match **Pod**, and use a `validate` rule with a `pattern` that rejects any container image ending in `:latest`. Use the existing `/home/student/policy/require-team-label.yaml` as a shape to copy from.

## Tasks

1. **The file is a `ClusterPolicy` named `disallow-latest-tag` in Enforce mode** — 
2. **It matches Pods and rejects images that end in `:latest`** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `cp /home/student/policy/require-team-label.yaml /home/student/disallow-latest.yaml`, then edit it.
2. The field is `validationFailureAction: Enforce`.
</details>

<details><summary>Task 2 hints</summary>

1. In a pattern, `!*:latest` means "anything except ending in :latest".
2. The image field is under `spec.containers[*].image`; use `=(containers)` or `containers:` with `- image:`.
</details>

<details><summary>Solution</summary>

```bash
cp /home/student/policy/require-team-label.yaml /home/student/disallow-latest.yaml
sed -i s/require-team-label/disallow-latest-tag/ /home/student/disallow-latest.yaml
printf '    validate:\n      message: "no latest tag"\n      pattern:\n        spec:\n          containers:\n          - image: "!*:latest"\n' >> /home/student/disallow-latest.yaml
```
</details>
