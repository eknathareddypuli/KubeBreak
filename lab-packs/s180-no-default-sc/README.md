# A PVC without a class stays Pending: no default StorageClass

**Track:** CKA · **Level:** Intermediate · **Time:** 10 min · **Namespace:** `sc-lab`

Teams create PVCs without a `storageClassName` and expect dynamic provisioning. Since a clean-up, the claim `data` in `sc-lab` stays `Pending` with the event "no storage class is set". The cluster has two StorageClasses, `standard` and `fast`. Make `standard` the default again, without editing the claim, and get the `app` pod Running.

## Tasks

1. **Find which StorageClass is the default (and that none is)** — 
2. **`data` is Bound and `app` is Running** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get sc`: the default carries `(default)` after its name.
2. The marker is the annotation `storageclass.kubernetes.io/is-default-class: "true"`.
</details>

<details><summary>Task 2 hints</summary>

1. The claim was created without a class; once a default exists the binder picks it up.
2. `kubectl get pvc,pod -n sc-lab`
</details>

<details><summary>Solution</summary>

```bash
kubectl get sc
kubectl annotate sc standard storageclass.kubernetes.io/is-default-class=true
kubectl get pvc,pod -n sc-lab
```
</details>
