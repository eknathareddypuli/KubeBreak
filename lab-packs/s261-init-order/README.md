# Two init containers in the wrong order

**Track:** CKAD · **Level:** Intermediate · **Time:** 8 min · **Namespace:** `boot`

Pod template of `app` in `boot` has two init containers: `wait-config` reads `/work/config.json` and `make-config` writes it. They are listed in the wrong order, so `wait-config` runs first and finds nothing. Init containers run in the order listed. Put `make-config` first and keep the shared `emptyDir` volume `work` mounted in both.

## Tasks

1. **`make-config` is the first init container** — 
2. **Both init containers still mount `work`** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get deploy app -n boot -o jsonpath="{.spec.template.spec.initContainers[*].name}"`
</details>

<details><summary>Task 2 hints</summary>

1. Reordering must not drop the volume mounts.
</details>

<details><summary>Solution</summary>

```bash
kubectl patch deploy app -n boot --type=json -p '[{"op":"replace","path":"/spec/template/spec/initContainers","value":[{"name":"make-config","image":"busybox:1.36","command":["sh","-c","echo {} > /work/config.json"],"volumeMounts":[{"name":"work","mountPath":"/work"}]},{"name":"wait-config","image":"busybox:1.36","command":["sh","-c","cat /work/config.json"],"volumeMounts":[{"name":"work","mountPath":"/work"}]}]}]'
kubectl get deploy app -n boot -o jsonpath="{.spec.template.spec.initContainers[*].name}"
```
</details>
