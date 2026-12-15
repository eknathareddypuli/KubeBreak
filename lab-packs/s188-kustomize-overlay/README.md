# Kustomize: a prod overlay with a patch and a generated ConfigMap

**Track:** CKAD · **Level:** Intermediate · **Time:** 15 min · **Namespace:** `kust-lab`

The base in `/root/app/base` defines a `web` Deployment (1 replica, `nginx:1.24`) that reads a ConfigMap `settings` through `envFrom`. Create the overlay `/root/app/prod/kustomization.yaml` so that building it gives: every name prefixed `prod-`, 3 replicas, image `nginx:1.25`, a strategic-merge patch adding the label `tier: frontend` to the pod template, and a ConfigMap generated from the literal `MODE=production` (the generator rewrites the reference for you). Apply it into `kust-lab` with `kubectl apply -k`.

## Tasks

1. **Write the prod overlay** — 
2. **Apply it: `prod-web` runs 3 Ready replicas on `nginx:1.25`** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `resources: [../base]`, `namespace: kust-lab`, `namePrefix`, `replicas`, `images`, `patches` and `configMapGenerator` are the keys.
2. `kubectl kustomize /root/app/prod` previews the result.
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl apply -k /root/app/prod`
2. The generated ConfigMap has a hash suffix and the Deployment refers to that exact name.
</details>

<details><summary>Solution</summary>

```bash
mkdir -p /root/app/prod
cat > /root/app/prod/kustomization.yaml <<'EOF'
resources:
- ../base
namespace: kust-lab
namePrefix: prod-
replicas:
- name: web
  count: 3
images:
- name: nginx
  newTag: "1.25"
patches:
- patch: |-
    apiVersion: apps/v1
    kind: Deployment
    metadata:
      name: web
    spec:
      template:
        metadata:
          labels:
            tier: frontend
configMapGenerator:
- name: settings
  literals:
  - MODE=production
EOF
kubectl kustomize /root/app/prod
kubectl apply -k /root/app/prod
kubectl rollout status deploy/prod-web -n kust-lab
```
</details>
