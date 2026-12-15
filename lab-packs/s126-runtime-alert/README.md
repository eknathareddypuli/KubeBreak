# Runtime alert: who spawned a shell in production?

**Track:** CKS · **Level:** Advanced · **Time:** 12 min · **Namespace:** `prod-r`

The runtime-security agent logged alerts in `/var/log/falco/events.log`. Find the **pod that spawned a shell**, record its name in `/home/student/finding.txt`, remove it, and harden the `billing` Deployment so a container cannot be written to.

## Tasks

1. **Write the name of the pod that spawned the shell to `/home/student/finding.txt`** — 
2. **Remove the compromised pod** — 
3. **Make the `billing` containers read-only** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `grep -i shell /var/log/falco/events.log`
2. Read the `pod=` field of the CRITICAL line, not the decoys.
3. `echo <pod-name> > /home/student/finding.txt`
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl get pods -n prod-r`
2. It is a bare pod: nothing recreates it.
3. `kubectl delete pod report-job-7c4 -n prod-r`
</details>

<details><summary>Task 3 hints</summary>

1. `securityContext.readOnlyRootFilesystem: true` on the container.
2. `kubectl patch deploy billing -n prod-r --type=json -p '[{"op":"add","path":"/spec/template/spec/containers/0/securityContext","value":{"readOnlyRootFilesystem":true}}]'`
3. Apps that need to write get an emptyDir volume for just that path.
</details>

<details><summary>Solution</summary>

```bash
grep -i shell /var/log/falco/events.log
echo report-job-7c4 > /home/student/finding.txt
kubectl delete pod report-job-7c4 -n prod-r
kubectl patch deployment billing -n prod-r --type=json -p '[{"op":"add","path":"/spec/template/spec/containers/0/securityContext","value":{"readOnlyRootFilesystem":true}}]'
kubectl get pods -n prod-r
```
</details>
