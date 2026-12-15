# Registry rate limit: three Deployments stuck on pulls

**Track:** CKA, CKAD · **Level:** Advanced · **Time:** 12 min · **Namespace:** `hub`

Three Deployments in `hub` (`api`, `web`, `jobs`) pull public images anonymously from the shared node IP, and the registry now answers `toomanyrequests`. Create a registry credential Secret `hub-login` (any username and password, server `https://index.docker.io/v1/`), attach it **once** to the namespace default ServiceAccount so every workload benefits, and recover all three.

## Tasks

1. **Secret `hub-login` is a docker-registry Secret in `hub`** — 
2. **The `default` ServiceAccount carries it** — 
3. **All three Deployments are Ready** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl create secret docker-registry hub-login --docker-server=... --docker-username=... --docker-password=... -n hub`
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl patch serviceaccount default -n hub -p '{"imagePullSecrets":[{"name":"hub-login"}]}'`
</details>

<details><summary>Task 3 hints</summary>

1. Pods retry pulls; if one is stuck, `kubectl rollout restart deployment/NAME -n hub`.
</details>

<details><summary>Solution</summary>

```bash
kubectl create secret docker-registry hub-login --docker-server=https://index.docker.io/v1/ --docker-username=ci --docker-password=s3cret -n hub
kubectl patch serviceaccount default -n hub -p '{"imagePullSecrets":[{"name":"hub-login"}]}'
kubectl rollout restart deployment/api -n hub
kubectl rollout restart deployment/web -n hub
kubectl rollout restart deployment/jobs -n hub
```
</details>
