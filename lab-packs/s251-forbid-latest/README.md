# Pin the image, then forbid `:latest` for the namespace

**Track:** CKS, CKAD · **Level:** Expert · **Time:** 15 min · **Namespace:** `pin`

Deployment `site` in `pin` runs `nginx:latest`, so two nodes can run different builds. Pin it to `nginx:1.25`, then make the cluster itself refuse any Deployment in `pin` whose image ends in `:latest`: a ValidatingAdmissionPolicy `no-latest` and a binding that **denies** in namespace `pin`.

## Tasks

1. **`site` runs the pinned tag `nginx:1.25` and is Ready** — 
2. **A policy and a Deny binding exist** — 
3. **A `:latest` Deployment is rejected in `pin`** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl set image deployment/site site=nginx:1.25 -n pin`
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl explain validatingadmissionpolicy.spec.validations`
2. Expression: `object.spec.template.spec.containers.all(c, !c.image.endsWith(":latest"))`
3. Binding: `validationActions: ["Deny"]`, namespaceSelector on `kubernetes.io/metadata.name: pin`.
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl -n pin create deployment x --image=nginx:latest` should now fail.
</details>

<details><summary>Solution</summary>

```bash
kubectl set image deployment/site site=nginx:1.25 -n pin
kubectl apply -f - <<EOF
apiVersion: admissionregistration.k8s.io/v1
kind: ValidatingAdmissionPolicy
metadata:
  name: no-latest
spec:
  failurePolicy: Fail
  matchConstraints:
    resourceRules:
    - apiGroups: ["apps"]
      apiVersions: ["v1"]
      operations: ["CREATE", "UPDATE"]
      resources: ["deployments"]
  validations:
  - expression: "object.spec.template.spec.containers.all(c, !c.image.endsWith(':latest'))"
    message: "images must not use the latest tag"
EOF
kubectl apply -f - <<EOF
apiVersion: admissionregistration.k8s.io/v1
kind: ValidatingAdmissionPolicyBinding
metadata:
  name: no-latest-pin
spec:
  policyName: no-latest
  validationActions: ["Deny"]
  matchResources:
    namespaceSelector:
      matchLabels:
        kubernetes.io/metadata.name: pin
EOF
```
</details>
