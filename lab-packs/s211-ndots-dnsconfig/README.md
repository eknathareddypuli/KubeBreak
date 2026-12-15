# DNS: every external lookup tries five search domains first

**Track:** CKA · **Level:** Advanced · **Time:** 15 min · **Namespace:** `dns-lab`

Deployment `fetcher` in `dns-lab` calls `api.partner.example.com`, a name with two dots. With the default `ndots:5` the resolver first tries it as a relative name under every search domain, so each call costs several failed queries. The application cannot be changed. Reduce the extra lookups from the pod spec only, and keep the pods using the cluster DNS for Service names.

## Tasks

1. **Read the resolver settings of a `fetcher` pod** — 
2. **`fetcher` pods use `ndots:1` through `dnsConfig`** — 
3. **Cluster DNS still in use** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl exec deploy/fetcher -n dns-lab -- cat /etc/resolv.conf`.
2. Note the search list and `options ndots:5`.
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl edit deploy fetcher -n dns-lab` and add under the pod spec `dnsConfig: {options: [{name: ndots, value: "1"}]}`.
2. The pods are replaced by the rollout.
</details>

<details><summary>Task 3 hints</summary>

1. `dnsPolicy` stays `ClusterFirst`.
2. Check the new pod: `cat /etc/resolv.conf` still lists the cluster nameserver and now says `ndots:1`.
</details>

<details><summary>Solution</summary>

```bash
kubectl exec deploy/fetcher -n dns-lab -- cat /etc/resolv.conf
kubectl patch deploy fetcher -n dns-lab --type=merge -p '{"spec":{"template":{"spec":{"dnsConfig":{"options":[{"name":"ndots","value":"1"}]}}}}}'
kubectl rollout status deploy/fetcher -n dns-lab
kubectl exec deploy/fetcher -n dns-lab -- cat /etc/resolv.conf
```
</details>
