# Write the audit policy: log secret access, but never its content

**Track:** CKS · **Level:** Advanced · **Time:** 15 min · **Namespace:** `kube-system`

The draft `/etc/kubernetes/audit-policy.yaml` logs every request at `RequestResponse`: it is huge and it writes Secret bodies into the audit log. Rewrite it so that Secrets and ConfigMaps are logged at `Metadata` only, RBAC objects (roles, rolebindings and the cluster variants) at `RequestResponse`, the noisy `RequestReceived` stage is omitted, and everything else is `Metadata`. Then enable the policy on the API server manifest.

## Tasks

1. **The policy omits `RequestReceived` and ends with a `Metadata` catch-all** — 
2. **Secrets and ConfigMaps are `Metadata`, RBAC resources are `RequestResponse`, and no rule logs secrets with a body** — 
3. **The API server loads the policy and writes a log, with both paths mounted** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `omitStages:` is a top-level list in the Policy.
2. The last rule is `- level: Metadata` with no resources.
</details>

<details><summary>Task 2 hints</summary>

1. Specific rules go first, the catch-all last.
2. A rule is `- level: X` plus `resources: - group: "" resources: ["secrets","configmaps"]`.
3. RBAC lives in group `rbac.authorization.k8s.io`.
</details>

<details><summary>Task 3 hints</summary>

1. Add `--audit-policy-file=/etc/kubernetes/audit-policy.yaml` and `--audit-log-path=/var/log/kubernetes/audit/audit.log` to the command.
2. Add a hostPath volume and a volumeMount for the policy file and for the log directory.
</details>

<details><summary>Solution</summary>

```bash
cat > /etc/kubernetes/audit-policy.yaml <<'EOF'
apiVersion: audit.k8s.io/v1
kind: Policy
omitStages:
- "RequestReceived"
rules:
- level: Metadata
  resources:
  - group: ""
    resources: ["secrets", "configmaps"]
- level: RequestResponse
  resources:
  - group: "rbac.authorization.k8s.io"
    resources: ["roles", "rolebindings", "clusterroles", "clusterrolebindings"]
- level: Metadata
EOF
cat > /etc/kubernetes/manifests/kube-apiserver.yaml <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: kube-apiserver-cp1
  namespace: kube-system
spec:
  containers:
  - name: kube-apiserver
    image: registry.k8s.io/kube-apiserver:v1.30.2
    command:
    - kube-apiserver
    - --advertise-address=10.0.0.10
    - --authorization-mode=Node,RBAC
    - --etcd-servers=https://127.0.0.1:2379
    - --audit-policy-file=/etc/kubernetes/audit-policy.yaml
    - --audit-log-path=/var/log/kubernetes/audit/audit.log
    volumeMounts:
    - mountPath: /etc/kubernetes/pki
      name: k8s-certs
      readOnly: true
    - mountPath: /etc/kubernetes/audit-policy.yaml
      name: audit
      readOnly: true
    - mountPath: /var/log/kubernetes/audit
      name: audit-log
  volumes:
  - hostPath:
      path: /etc/kubernetes/pki
      type: DirectoryOrCreate
    name: k8s-certs
  - hostPath:
      path: /etc/kubernetes/audit-policy.yaml
      type: File
    name: audit
  - hostPath:
      path: /var/log/kubernetes/audit
      type: DirectoryOrCreate
    name: audit-log
EOF
```
</details>
