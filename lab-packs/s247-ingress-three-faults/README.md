# Ingress that never serves: class, TLS Secret, backend port

**Track:** CKA, CKAD · **Level:** Advanced · **Time:** 15 min · **Namespace:** `edge`

Ingress `site` in `edge` should serve `site.example.test` over TLS to Service `site` on port 80, but the controller ignores it. Three things are wrong and they hide behind each other. IngressClass `nginx` exists.

## Tasks

1. **The Ingress selects IngressClass `nginx`** — 
2. **The TLS Secret `site-tls` exists in `edge`** — 
3. **The backend port matches the Service (80)** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get ingressclass`
2. `spec.ingressClassName: nginx` (the old annotation is deprecated).
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl get secret -A | grep site-tls`: it is in `default`.
2. Move or copy it: `kubectl get secret site-tls -n default -o yaml` then recreate it in `edge`.
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl get svc site -n edge`
2. Compare with `spec.rules[].http.paths[].backend.service.port.number`.
</details>

<details><summary>Solution</summary>

```bash
kubectl patch ingress site -n edge --type=json -p '[{"op":"add","path":"/spec/ingressClassName","value":"nginx"},{"op":"replace","path":"/spec/rules/0/http/paths/0/backend/service/port/number","value":80}]'
kubectl create secret generic site-tls --from-literal=tls.crt=LS0tZmFrZQ== --from-literal=tls.key=LS0tZmFrZQ== -n edge
```
</details>
