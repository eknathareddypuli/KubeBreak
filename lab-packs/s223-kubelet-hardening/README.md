# Kubelet config: anonymous access, AlwaysAllow and the read-only port

**Track:** CKS, CKA · **Level:** Advanced · **Time:** 10 min · **Namespace:** `default`

A benchmark scan flags the kubelet configuration copy in `/home/student/kubelet-config.yaml`: anonymous requests are allowed, authorization is `AlwaysAllow`, and the unauthenticated read-only port is open. Fix those three settings and leave the rest of the file as it is. Do not change the certificate paths.

## Tasks

1. **Anonymous authentication is off** — 
2. **Authorization mode is Webhook** — 
3. **Read-only port is closed and nothing else changed** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. Change `anonymous.enabled` to `false`.
</details>

<details><summary>Task 2 hints</summary>

1. `mode: Webhook`
</details>

<details><summary>Task 3 hints</summary>

1. `readOnlyPort: 0`
2. The certificate path and cgroupDriver must stay.
</details>

<details><summary>Solution</summary>

```bash
cat /home/student/kubelet-config.yaml
cat > /home/student/kubelet-config.yaml <<EOF
apiVersion: kubelet.config.k8s.io/v1beta1
kind: KubeletConfiguration
authentication:
  anonymous:
    enabled: false
  webhook:
    enabled: true
  x509:
    clientCAFile: /etc/kubernetes/pki/ca.crt
authorization:
  mode: Webhook
readOnlyPort: 0
cgroupDriver: systemd
clusterDomain: cluster.local
EOF
cat /home/student/kubelet-config.yaml
```
</details>
