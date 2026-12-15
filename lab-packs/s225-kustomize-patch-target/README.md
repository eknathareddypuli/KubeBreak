# Kustomize: the patch builds without error and changes nothing

**Track:** CKA, CKAD · **Level:** Intermediate · **Time:** 12 min · **Namespace:** `kust-t`

The overlay in `/root/app/prod` should give the Deployment 3 replicas and the label `tier: frontend`. Building the overlay prints no error, yet the output still shows 1 replica and no tier label. Fix the overlay, leave the base untouched, and apply the overlay to namespace `kust-t`.

## Tasks

1. **Find why the patch does nothing** — 
2. **The patch names the Deployment from the base** — 
3. **Apply the overlay: 3 replicas with the tier label** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl kustomize /root/app/prod` and `cat /root/app/base/deployment.yaml`.
2. Compare the patch `metadata.name` with the base.
</details>

<details><summary>Task 2 hints</summary>

1. In the overlay change `name: web` to `name: webapp`. Do not edit the base.
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl apply -k /root/app/prod`
</details>

<details><summary>Solution</summary>

```bash
kubectl kustomize /root/app/prod
sed -i 's/      name: web$/      name: webapp/' /root/app/prod/kustomization.yaml
kubectl apply -k /root/app/prod
kubectl get pods -n kust-t
```
</details>
