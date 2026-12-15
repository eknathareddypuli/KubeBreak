# Helm upgrade without losing the values you set

**Track:** CKAD · **Level:** Intermediate · **Time:** 12 min · **Namespace:** `helm-lab`

The release `shop` (chart `kd/web`) in `helm-lab` was installed with `replicaCount=3` and `service.type=NodePort`. Release notes say to move to image tag `1.26`. Upgrade the release so that **only** the image tag changes: it must still run 3 replicas and keep the NodePort Service. Check `helm get values shop` before and after. The chart names its objects `<release>-web`: the Deployment and the Service are both called `shop-web`.

## Tasks

1. **Read the values the release was installed with** — 
2. **Upgrade to image tag 1.26 keeping 3 replicas and the NodePort Service** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `helm get values shop -n helm-lab`
</details>

<details><summary>Task 2 hints</summary>

1. `helm upgrade shop kd/web -n helm-lab --reuse-values --set image.tag=1.26`
</details>

<details><summary>Solution</summary>

```bash
helm get values shop -n helm-lab
helm upgrade shop kd/web -n helm-lab --reuse-values --set image.tag=1.26
helm history shop -n helm-lab
```
</details>
