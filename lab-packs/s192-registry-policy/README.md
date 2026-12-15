# Only images from the internal registry: a ValidatingAdmissionPolicy

**Track:** CKS · **Level:** Advanced · **Time:** 15 min · **Namespace:** `reg-lab`

Policy: pods in namespaces labelled `registry-policy=enforced` may only use images from `registry.example.com/`. Write a **ValidatingAdmissionPolicy** (CEL) named `internal-registry-only` and a **binding** that enforces it with `Deny` in those namespaces. Namespace `reg-lab` is labelled. Prove it: a pod using `docker.io/library/nginx:1.25` is rejected and a pod `web-ok` using `registry.example.com/team/web:1.0` is admitted.

## Tasks

1. **Create the policy and its Deny binding** — 
2. **A pod from the compliant registry is admitted** — 
3. **A pod from Docker Hub is rejected (no pod `rogue` exists)** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl explain validatingadmissionpolicy.spec.validations`
2. CEL: `object.spec.containers.all(c, c.image.startsWith("registry.example.com/"))`
3. The binding needs `policyName`, `validationActions: [Deny]` and a `matchResources.namespaceSelector`.
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl run web-ok -n reg-lab --image=registry.example.com/team/web:1.0`
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl run rogue -n reg-lab --image=docker.io/library/nginx:1.25` must fail with a denied message.
</details>

<details><summary>Solution</summary>

```bash
kubectl apply -f - <<'EOF'
apiVersion: admissionregistration.k8s.io/v1
kind: ValidatingAdmissionPolicy
metadata:
  name: internal-registry-only
spec:
  failurePolicy: Fail
  matchConstraints:
    resourceRules:
    - apiGroups: [""]
      apiVersions: ["v1"]
      operations: ["CREATE", "UPDATE"]
      resources: ["pods"]
  validations:
  - expression: "object.spec.containers.all(c, c.image.startsWith('registry.example.com/'))"
    message: "images must come from registry.example.com"
---
apiVersion: admissionregistration.k8s.io/v1
kind: ValidatingAdmissionPolicyBinding
metadata:
  name: internal-registry-only
spec:
  policyName: internal-registry-only
  validationActions: [Deny]
  matchResources:
    namespaceSelector:
      matchLabels:
        registry-policy: enforced
EOF
kubectl run web-ok -n reg-lab --image=registry.example.com/team/web:1.0
```
</details>
