# CRD accepts anything: add a required field and an enum

**Track:** CKA, CKAD · **Level:** Advanced · **Time:** 15 min · **Namespace:** `default`

CRD `backups.ops.example.io` has a schema, but nothing is required, so objects without a `schedule` are accepted and later break the operator. Make `spec.schedule` required and restrict `spec.kind` to `full` or `incremental`. Then prove it: `/home/student/bad.yaml` must be rejected by a server-side dry run, and `/home/student/good.yaml` must be created.

## Tasks

1. **The schema requires `schedule` and limits `kind` to two values** — 
2. **`bad.yaml` is rejected by a server-side dry run** — 
3. **`good.yaml` is created** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl edit crd backups.ops.example.io`
2. Under `spec` add `required: ["schedule"]` and `enum: ["full","incremental"]` on `kind`.
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl apply --dry-run=server -f /home/student/bad.yaml` must fail.
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl apply -f /home/student/good.yaml`
</details>

<details><summary>Solution</summary>

```bash
kubectl patch crd backups.ops.example.io --type=json -p '[{"op":"add","path":"/spec/versions/0/schema/openAPIV3Schema/properties/spec/required","value":["schedule"]},{"op":"add","path":"/spec/versions/0/schema/openAPIV3Schema/properties/spec/properties/kind/enum","value":["full","incremental"]}]'
kubectl apply --dry-run=server -f /home/student/bad.yaml
kubectl apply -f /home/student/good.yaml
```
</details>
