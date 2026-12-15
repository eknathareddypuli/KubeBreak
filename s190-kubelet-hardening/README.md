# Harden the kubelet: no anonymous access, no AlwaysAllow, no read-only port

**Track:** CKS · **Level:** Advanced · **Time:** 12 min · **Namespace:** `default`

A node audit found the kubelet on `worker1` accepts **anonymous** requests, authorizes **everything**, and serves an unauthenticated **read-only port**. Fix `/var/lib/kubelet/config.yaml`: anonymous auth off, webhook authentication on, authorization mode `Webhook`, read-only port disabled. Keep the client CA and the DNS settings as they are.

## Tasks

1. **Anonymous requests are off and webhook authentication is on** — 
2. **Authorization is `Webhook` and the read-only port is closed** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `authentication.anonymous.enabled: false`
2. `authentication.webhook.enabled: true`
</details>

<details><summary>Task 2 hints</summary>

1. `authorization.mode: Webhook` delegates decisions to the API server.
2. `readOnlyPort: 0` disables the port.
</details>

<details><summary>Solution</summary>

```bash
cat > /var/lib/kubelet/config.yaml <<'EOF'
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
clusterDNS:
- 10.96.0.10
clusterDomain: cluster.local
cgroupDriver: systemd
EOF
```
</details>
