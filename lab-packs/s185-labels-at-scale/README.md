# Label, annotate and select at scale

**Track:** CKAD, CKA · **Level:** Beginner · **Time:** 10 min · **Namespace:** `lbl-lab`

Six pods run in `lbl-lab`: four labelled `env=prod`, two `env=dev`. The platform team wants every **prod** pod to carry `team=payments`, to lose the obsolete label `legacy`, and to be annotated `owner=payments-oncall`. The dev pods must not change at all. Do it with selectors, not pod by pod.

## Tasks

1. **Every prod pod has `team=payments`** — 
2. **No prod pod has the `legacy` label any more** — 
3. **Every prod pod is annotated `owner=payments-oncall`** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl label pods -l env=prod team=payments -n lbl-lab`
</details>

<details><summary>Task 2 hints</summary>

1. A label is removed by suffixing its key with a dash: `legacy-`.
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl annotate pods -l env=prod owner=payments-oncall -n lbl-lab`
</details>

<details><summary>Solution</summary>

```bash
kubectl get pods -n lbl-lab --show-labels
kubectl label pods -l env=prod team=payments -n lbl-lab
kubectl label pods -l env=prod legacy- -n lbl-lab
kubectl annotate pods -l env=prod owner=payments-oncall -n lbl-lab
```
</details>
