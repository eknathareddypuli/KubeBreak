# Debug sidecar cannot see the app process

**Track:** CKAD, CKA · **Level:** Intermediate · **Time:** 8 min · **Namespace:** `dbg`

Pods of `web` in `dbg` have a busybox `toolbox` sidecar, but `ps` inside it shows only itself, never nginx. Containers in a pod have separate process tables unless the pod shares one. Turn on process-namespace sharing for the pod template.

## Tasks

1. **`shareProcessNamespace` is true and the pod is Ready** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl explain pod.spec.shareProcessNamespace`
</details>

<details><summary>Solution</summary>

```bash
kubectl patch deploy web -n dbg -p '{"spec":{"template":{"spec":{"shareProcessNamespace":true}}}}'
```
</details>
