# Encrypt Secrets at rest in etcd

**Track:** CKS · **Level:** Advanced · **Time:** 15 min · **Namespace:** `secops`

An audit found Secrets stored in etcd as plain base64. Create an `EncryptionConfiguration` at `/etc/kubernetes/enc/enc.yaml` that encrypts `secrets` with **aescbc** (a fresh 32-byte key) and keeps `identity` as the last provider, then wire it into the kube-apiserver manifest.

## Tasks

1. **Write `/etc/kubernetes/enc/enc.yaml`: `secrets` encrypted with `aescbc`, `identity` last** — 
2. **Use a real 32-byte key (base64), not a placeholder** — 
3. **Tell the API server: flag and a volume for the file** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. Kind `EncryptionConfiguration`, apiVersion `apiserver.config.k8s.io/v1`.
2. Providers are tried in order: the FIRST one encrypts new writes.
3. `resources: [{resources: [secrets], providers: [{aescbc: {keys: [...]}}, {identity: {}}]}]`
</details>

<details><summary>Task 2 hints</summary>

1. `openssl rand -base64 32` prints one.
2. A 32-byte key is 44 base64 characters.
3. The key goes in `keys: [{name: key1, secret: <value>}]`.
</details>

<details><summary>Task 3 hints</summary>

1. Add `--encryption-provider-config=/etc/kubernetes/enc/enc.yaml` to the command.
2. The API server runs in a container: it needs a hostPath volume and a volumeMount for `/etc/kubernetes/enc`.
3. Edit `/etc/kubernetes/manifests/kube-apiserver.yaml`.
</details>

<details><summary>Solution</summary>

```bash
cat > /etc/kubernetes/enc/enc.yaml <<'EOF'
apiVersion: apiserver.config.k8s.io/v1
kind: EncryptionConfiguration
resources:
- resources:
  - secrets
  providers:
  - aescbc:
      keys:
      - name: key1
        secret: 1BbIdaKxDQoN8OhI3fu9/MG5cF7O06h2iruumtYsdNK=
  - identity: {}
EOF
sed -i 's#    - --etcd-servers=https://127.0.0.1:2379#    - --etcd-servers=https://127.0.0.1:2379\n    - --encryption-provider-config=/etc/kubernetes/enc/enc.yaml#' /etc/kubernetes/manifests/kube-apiserver.yaml
sed -i 's#    volumeMounts:#    volumeMounts:\n    - mountPath: /etc/kubernetes/enc\n      name: enc\n      readOnly: true#' /etc/kubernetes/manifests/kube-apiserver.yaml
sed -i 's#  volumes:#  volumes:\n  - hostPath:\n      path: /etc/kubernetes/enc\n      type: DirectoryOrCreate\n    name: enc#' /etc/kubernetes/manifests/kube-apiserver.yaml
```
</details>
