/* S244–S255: storage reclaim, legacy API/labels, ingress, audit hunt, node updates, pull limits, admission, secret rotation,
   and three two-stage "why did it come back" labs (the fix is undone by something else). Original scenarios, simulator-verified (simOnly). */
(function (root) {
  'use strict';
  var KL = root.KL = root.KL || {}, Labs = KL.Labs || require('../labs-engine.js');
  function T(title, hints, assert, desc) { return { id: '', title: title, desc: desc || '', hints: hints, assert: assert }; }
  function L(o) { o.tasks.forEach(function (t, i) { t.id = String(i + 1); }); if (o.stage2) o.stage2.tasks.forEach(function (t, i) { t.id = 'b' + (i + 1); }); o.curriculum = true; o.simOnly = true; return o; }
  function Y() { return Array.prototype.slice.call(arguments).join('\n') + '\n'; }
  function NSY(n) { return Y('apiVersion: v1', 'kind: Namespace', 'metadata:', '  name: ' + n); }
  var D = Labs.y.dep, P = Labs.y.pod, SVC = Labs.y.svc;

  // audit log for S248: many requests, one ServiceAccount dominates
  var AUDIT = (function () {
    var who = ['system:serviceaccount:shop:web', 'system:serviceaccount:shop:cart', 'system:serviceaccount:ops:backup', 'system:kube-scheduler', 'admin'], o = [], i;
    for (i = 0; i < 48; i++) o.push('2026-12-14T02:' + (10 + (i % 40)) + ':00Z user=' + who[i % 5] + ' verb=get resource=pods code=200');
    for (i = 0; i < 90; i++) o.push('2026-12-14T02:' + (10 + (i % 40)) + ':01Z user=system:serviceaccount:metrics:scraper verb=list resource=pods code=200');
    return o.join('\n') + '\n';
  })();
  var UPG = '// Unattended-Upgrade is on: nodes patch and reboot on their own\nAPT::Periodic::Update-Package-Lists "1";\nAPT::Periodic::Unattended-Upgrade "1";\n';
  var NETD = '[Network]\nManageForeignRoutes=yes\n';
  var MANIFEST = Y('apiVersion: apps/v1', 'kind: Deployment', 'metadata:', '  name: orders', '  namespace: pipe', 'spec:', '  replicas: 2', '  selector:', '    matchLabels:', '      app: orders', '  template:', '    metadata:', '      labels:', '        app: orders', '    spec:', '      containers:', '      - name: orders', '        image: nginx:1.255');

  Labs.register([
    L({ id: 's244-pv-retain-released', num: 'S244', title: 'Keep the data: Retain, Released and re-bind a PV', diff: 'Advanced', track: ['CKA'], domain: 'Storage', time: '12 min', ns: 'ledger',
      story: 'PersistentVolume `ledger-pv` holds the accounting database. It uses reclaim policy **Delete**, and the team wants to delete the claim `pgdata` to rebuild the app. That would destroy the volume. Switch the policy so the data survives, delete the claim, then make the same volume usable again through a new claim `pgdata-restored` (do not create a new volume).',
      caution: 'Reclaim policy `Delete` removes the backing volume when the claim goes. Change the policy **before** deleting the claim. A Released PV will not bind again until its `claimRef` is cleared.',
      setup: [NSY('ledger'), Y('apiVersion: v1', 'kind: PersistentVolume', 'metadata:', '  name: ledger-pv', 'spec:', '  capacity:', '    storage: 1Gi', '  accessModes: ["ReadWriteOnce"]', '  persistentVolumeReclaimPolicy: Delete', '  storageClassName: manual', '  hostPath:', '    path: /data/ledger'), Y('apiVersion: v1', 'kind: PersistentVolumeClaim', 'metadata:', '  name: pgdata', '  namespace: ledger', 'spec:', '  storageClassName: manual', '  accessModes: ["ReadWriteOnce"]', '  resources:', '    requests:', '      storage: 1Gi')],
      tasks: [
        T('The PV keeps its data when the claim goes (Retain)', ['`kubectl get pv ledger-pv -o yaml`: find the reclaim policy.', '`kubectl patch pv ledger-pv -p ...` sets `spec.persistentVolumeReclaimPolicy`.', 'Do this first, then delete the claim.'], [{ t: 'jp', ref: 'pv/ledger-pv', path: '.spec.persistentVolumeReclaimPolicy', eq: 'Retain' }, { t: 'count', kind: 'PersistentVolume', min: 1, max: 1 }]),
        T('The old claim is gone and the volume is still there', ['`kubectl delete pvc pgdata -n ledger`', '`kubectl get pv`: status is now Released.'], [{ t: 'absent', ref: 'pvc/pgdata', ns: 'ledger' }, { t: 'exists', ref: 'pv/ledger-pv' }]),
        T('A new claim `pgdata-restored` is Bound to `ledger-pv`', ['A Released PV still points at the old claim: `kubectl patch pv ledger-pv -p \'{"spec":{"claimRef":null}}\'`', 'Create a PVC with `storageClassName: manual`, 1Gi, ReadWriteOnce and `volumeName: ledger-pv`.', '`kubectl get pv,pvc -n ledger`'], [{ t: 'jp', ref: 'pvc/pgdata-restored', ns: 'ledger', path: '.status.phase', eq: 'Bound' }, { t: 'jp', ref: 'pvc/pgdata-restored', ns: 'ledger', path: '.spec.volumeName', eq: 'ledger-pv' }])],
      solution: ['kubectl patch pv ledger-pv -p \'{"spec":{"persistentVolumeReclaimPolicy":"Retain"}}\'', 'kubectl delete pvc pgdata -n ledger', 'kubectl patch pv ledger-pv -p \'{"spec":{"claimRef":null}}\'',
        'kubectl apply -f - <<EOF\napiVersion: v1\nkind: PersistentVolumeClaim\nmetadata:\n  name: pgdata-restored\n  namespace: ledger\nspec:\n  storageClassName: manual\n  volumeName: ledger-pv\n  accessModes: ["ReadWriteOnce"]\n  resources:\n    requests:\n      storage: 1Gi\nEOF'] }),

    L({ id: 's245-legacy-master-selector', num: 'S245', title: 'Legacy master label: Pending after a cluster rebuild', diff: 'Intermediate', track: ['CKA'], domain: 'Scheduling', time: '10 min', ns: 'legacy',
      story: 'Deployment `batch-runner` in `legacy` must run on the control-plane node (it reads static pod manifests). It was written years ago with the node selector `node-role.kubernetes.io/master`, and since the rebuild its pod stays Pending. Make it run on `cp1` without touching the node.',
      caution: 'Do not label nodes with an old name to make an old manifest work; update the manifest. Control-plane nodes are tainted, so selecting one is not enough: the pod must also tolerate the taint.',
      setup: [NSY('legacy'), D('batch-runner', 'legacy', 'nginx:1.25', 1, '', '      nodeSelector:\n        node-role.kubernetes.io/master: ""\n')],
      tasks: [
        T('The selector uses the current label name', ['`kubectl describe pod -n legacy`: FailedScheduling names the selector.', '`kubectl get nodes --show-labels`: the label is `node-role.kubernetes.io/control-plane`.'], [{ t: 'jp', ref: 'deploy/batch-runner', ns: 'legacy', path: '.spec.template.spec.nodeSelector', has: 'control-plane' }]),
        T('The pod tolerates the control-plane taint and runs on cp1', ['After the selector is right the event changes: a taint is not tolerated.', 'Add a toleration for key `node-role.kubernetes.io/control-plane`, effect NoSchedule (operator Exists).', '`kubectl get pods -n legacy -o wide`'], [{ t: 'podsReady', ns: 'legacy', sel: 'app=batch-runner', min: 1 }, { t: 'probe', cmd: 'kubectl get pods -n legacy -o wide', re: 'cp1' }])],
      solution: ['kubectl patch deploy batch-runner -n legacy --type=json -p \'[{"op":"replace","path":"/spec/template/spec/nodeSelector","value":{"node-role.kubernetes.io/control-plane":""}},{"op":"add","path":"/spec/template/spec/tolerations","value":[{"key":"node-role.kubernetes.io/control-plane","operator":"Exists","effect":"NoSchedule"}]}]\'', 'kubectl get pods -n legacy -o wide'] }),

    L({ id: 's246-no-longlived-token', num: 'S246', title: 'Replace a long-lived token Secret with a projected token', diff: 'Advanced', track: ['CKA', 'CKAD', 'CKS'], domain: 'Security', time: '12 min', ns: 'ci',
      story: 'Deployment `deployer` in `ci` mounts a Secret `ci-token` that someone removed from the cluster (long-lived ServiceAccount token Secrets are no longer created automatically). The pod cannot start. Do **not** recreate a token Secret. Mount a short-lived token with a projected volume instead: volume `api-token`, path `token`, expiry 3600 seconds.',
      caution: 'A static token Secret never expires and works from anywhere if it leaks. A projected serviceAccountToken is time-limited and bound to the pod.',
      setup: [NSY('ci'), D('deployer', 'ci', 'nginx:1.25', 1, '        volumeMounts:\n        - name: api-token\n          mountPath: /var/run/secrets/ci\n', '      volumes:\n      - name: api-token\n        secret:\n          secretName: ci-token\n')],
      tasks: [
        T('The volume is a projected ServiceAccount token (path `token`, 3600 s)', ['`kubectl explain pod.spec.volumes.projected.sources.serviceAccountToken`', 'Replace the whole volume; a volume has one source type.'], [{ t: 'jp', ref: 'deploy/deployer', ns: 'ci', path: '.spec.template.spec.volumes[0].projected.sources[0].serviceAccountToken.path', eq: 'token' }, { t: 'jp', ref: 'deploy/deployer', ns: 'ci', path: '.spec.template.spec.volumes[0].projected.sources[0].serviceAccountToken.expirationSeconds', eq: '3600' }]),
        T('The pod is Ready and no token Secret exists', ['`kubectl get pods -n ci`', 'No Secret may be created to make this work.'], [{ t: 'podsReady', ns: 'ci', sel: 'app=deployer', min: 1 }, { t: 'count', kind: 'Secret', ns: 'ci', max: 0 }])],
      solution: ['kubectl patch deploy deployer -n ci --type=json -p \'[{"op":"replace","path":"/spec/template/spec/volumes","value":[{"name":"api-token","projected":{"sources":[{"serviceAccountToken":{"path":"token","expirationSeconds":3600}}]}}]}]\'', 'kubectl get pods -n ci'] }),

    L({ id: 's247-ingress-three-faults', num: 'S247', title: 'Ingress that never serves: class, TLS Secret, backend port', diff: 'Advanced', track: ['CKA', 'CKAD'], domain: 'Networking', time: '15 min', ns: 'edge',
      story: 'Ingress `site` in `edge` should serve `site.example.test` over TLS to Service `site` on port 80, but the controller ignores it. Three things are wrong and they hide behind each other. IngressClass `nginx` exists.',
      caution: 'An Ingress reads its TLS Secret from **its own namespace** only. A Secret somewhere else is invisible to it, however well named.',
      setup: [NSY('edge'), Y('apiVersion: networking.k8s.io/v1', 'kind: IngressClass', 'metadata:', '  name: nginx', 'spec:', '  controller: k8s.io/ingress-nginx'), D('site', 'edge', 'nginx:1.25', 1, '        ports:\n        - containerPort: 80\n'), SVC('site', 'edge', 'site', 80), Y('apiVersion: v1', 'kind: Secret', 'metadata:', '  name: site-tls', '  namespace: default', 'type: kubernetes.io/tls', 'stringData:', '  tls.crt: LS0tZmFrZQ==', '  tls.key: LS0tZmFrZQ=='),
        Y('apiVersion: networking.k8s.io/v1', 'kind: Ingress', 'metadata:', '  name: site', '  namespace: edge', 'spec:', '  tls:', '  - hosts: ["site.example.test"]', '    secretName: site-tls', '  rules:', '  - host: site.example.test', '    http:', '      paths:', '      - path: /', '        pathType: Prefix', '        backend:', '          service:', '            name: site', '            port:', '              number: 8080')],
      tasks: [
        T('The Ingress selects IngressClass `nginx`', ['`kubectl get ingressclass`', '`spec.ingressClassName: nginx` (the old annotation is deprecated).'], [{ t: 'jp', ref: 'ingress/site', ns: 'edge', path: '.spec.ingressClassName', eq: 'nginx' }]),
        T('The TLS Secret `site-tls` exists in `edge`', ['`kubectl get secret -A | grep site-tls`: it is in `default`.', 'Move or copy it: `kubectl get secret site-tls -n default -o yaml` then recreate it in `edge`.'], [{ t: 'exists', ref: 'secret/site-tls', ns: 'edge' }]),
        T('The backend port matches the Service (80)', ['`kubectl get svc site -n edge`', 'Compare with `spec.rules[].http.paths[].backend.service.port.number`.'], [{ t: 'jp', ref: 'ingress/site', ns: 'edge', path: '.spec.rules[0].http.paths[0].backend.service.port.number', eq: '80' }])],
      solution: ['kubectl patch ingress site -n edge --type=json -p \'[{"op":"add","path":"/spec/ingressClassName","value":"nginx"},{"op":"replace","path":"/spec/rules/0/http/paths/0/backend/service/port/number","value":80}]\'',
        'kubectl create secret generic site-tls --from-literal=tls.crt=LS0tZmFrZQ== --from-literal=tls.key=LS0tZmFrZQ== -n edge'] }),

    L({ id: 's248-audit-api-flood', num: 'S248', title: 'Audit log hunt: who is flooding the API server?', diff: 'Advanced', track: ['CKS', 'CKA'], domain: 'Security', time: '15 min', ns: 'metrics',
      story: 'The API server is slow. The audit log is in `/home/student/audit.log` (one request per line, `user=` names the caller). Find which ServiceAccount makes by far the most requests, write **just its short name** (the part after the last colon) to `/home/student/offender.txt`, then stop the flood: its Deployment polls every 1 second (`POLL_INTERVAL`); set it to 60. Keep the pod running.',
      caution: 'Never delete or edit the audit log: it is evidence. Do not scale the offender to 0 as the "fix"; fix the setting.',
      files: [{ path: '/home/student/audit.log', content: AUDIT }],
      setup: [NSY('metrics'), D('scraper', 'metrics', 'nginx:1.25', 1, '        env:\n        - name: POLL_INTERVAL\n          value: "1"\n'), 'apiVersion: v1\nkind: ServiceAccount\nmetadata:\n  name: scraper\n  namespace: metrics\n'],
      tasks: [
        T('`/home/student/offender.txt` names the noisy ServiceAccount', ['`awk \'{print $2}\' /home/student/audit.log | sort | uniq -c | sort -rn`', 'Take the part after the last colon, e.g. with `cut -d: -f4`.', '`echo NAME > /home/student/offender.txt`'], [{ t: 'file', path: '/home/student/offender.txt', has: 'scraper' }]),
        T('`POLL_INTERVAL` is 60 and the pod stays Ready', ['`kubectl set env deployment/scraper POLL_INTERVAL=60 -n metrics`'], [{ t: 'jp', ref: 'deploy/scraper', ns: 'metrics', path: '.spec.template.spec.containers[0].env[0].value', eq: '60' }, { t: 'podsReady', ns: 'metrics', sel: 'app=scraper', min: 1 }])],
      solution: ['awk \'{print $2}\' /home/student/audit.log | sort | uniq -c | sort -rn', 'echo scraper > /home/student/offender.txt', 'kubectl set env deployment/scraper POLL_INTERVAL=60 -n metrics'] }),

    L({ id: 's249-node-autoupdate-plan', num: 'S249', title: 'Node auto-updates and a network setting: stage the rollout', diff: 'Advanced', track: ['CKA'], domain: 'Cluster Operations', time: '12 min', ns: 'ops',
      story: 'Two host config files sit in `/home/student/node-config/`: `20auto-upgrades` lets nodes patch and reboot on their own, and `networkd.conf` has `ManageForeignRoutes=yes`, which makes systemd-networkd delete routes the CNI added after a reload. Change the plan so that: automatic upgrades are **off** (`Unattended-Upgrade "0"`), `ManageForeignRoutes=no`, and nodes are labelled for a staged rollout: `worker1` gets `upgrade-wave=1`, `worker2` gets `upgrade-wave=2`.',
      caution: 'Unplanned automatic reboots take down all nodes of a pool at once. Stage upgrades in waves and drain before each. Edit copies of host files, never the only copy.',
      files: [{ path: '/home/student/node-config/20auto-upgrades', content: UPG }, { path: '/home/student/node-config/networkd.conf', content: NETD }],
      tasks: [
        T('Automatic upgrades are off in `20auto-upgrades`', ['`sed -i s/pattern/new/ file`', 'The value is the quoted number after `Unattended-Upgrade`.'], [{ t: 'file', path: '/home/student/node-config/20auto-upgrades', has: 'Unattended-Upgrade "0"' }]),
        T('`networkd.conf` sets `ManageForeignRoutes=no`', ['Only that line changes; keep the `[Network]` header.'], [{ t: 'file', path: '/home/student/node-config/networkd.conf', has: 'ManageForeignRoutes=no' }, { t: 'file', path: '/home/student/node-config/networkd.conf', has: '[Network]' }]),
        T('`worker1` is wave 1 and `worker2` is wave 2', ['`kubectl label node worker1 upgrade-wave=1`', '`kubectl get nodes -L upgrade-wave`'], [{ t: 'probe', cmd: 'kubectl get nodes -l upgrade-wave=1 -o name', re: 'worker1' }, { t: 'probe', cmd: 'kubectl get nodes -l upgrade-wave=2 -o name', re: 'worker2' }])],
      solution: ['sed -i \'s/Unattended-Upgrade "1"/Unattended-Upgrade "0"/\' /home/student/node-config/20auto-upgrades', 'sed -i \'s/ManageForeignRoutes=yes/ManageForeignRoutes=no/\' /home/student/node-config/networkd.conf', 'kubectl label node worker1 upgrade-wave=1', 'kubectl label node worker2 upgrade-wave=2'] }),

    L({ id: 's250-registry-rate-limit', num: 'S250', title: 'Registry rate limit: three Deployments stuck on pulls', diff: 'Advanced', track: ['CKA', 'CKAD'], domain: 'Troubleshooting', time: '12 min', ns: 'hub',
      story: 'Three Deployments in `hub` (`api`, `web`, `jobs`) pull public images anonymously from the shared node IP, and the registry now answers `toomanyrequests`. Create a registry credential Secret `hub-login` (any username and password, server `https://index.docker.io/v1/`), attach it **once** to the namespace default ServiceAccount so every workload benefits, and recover all three.',
      caution: 'Do not paste credentials into three manifests. Attach once to the ServiceAccount. In real life use a pull-through cache or mirror for CI bursts.',
      flags: { pullLimit: true },
      setup: [NSY('hub'), D('api', 'hub', 'nginx:1.25', 1), D('web', 'hub', 'httpd:2.4', 1), D('jobs', 'hub', 'redis:7', 1)],
      tasks: [
        T('Secret `hub-login` is a docker-registry Secret in `hub`', ['`kubectl create secret docker-registry hub-login --docker-server=... --docker-username=... --docker-password=... -n hub`'], [{ t: 'jp', ref: 'secret/hub-login', ns: 'hub', path: '.type', eq: 'kubernetes.io/dockerconfigjson' }]),
        T('The `default` ServiceAccount carries it', ['`kubectl patch serviceaccount default -n hub -p \'{"imagePullSecrets":[{"name":"hub-login"}]}\'`'], [{ t: 'jp', ref: 'sa/default', ns: 'hub', path: '.imagePullSecrets[0].name', eq: 'hub-login' }]),
        T('All three Deployments are Ready', ['Pods retry pulls; if one is stuck, `kubectl rollout restart deployment/NAME -n hub`.'], [{ t: 'podsReady', ns: 'hub', sel: 'app=api', min: 1 }, { t: 'podsReady', ns: 'hub', sel: 'app=web', min: 1 }, { t: 'podsReady', ns: 'hub', sel: 'app=jobs', min: 1 }])],
      solution: ['kubectl create secret docker-registry hub-login --docker-server=https://index.docker.io/v1/ --docker-username=ci --docker-password=s3cret -n hub', 'kubectl patch serviceaccount default -n hub -p \'{"imagePullSecrets":[{"name":"hub-login"}]}\'', 'kubectl rollout restart deployment/api -n hub', 'kubectl rollout restart deployment/web -n hub', 'kubectl rollout restart deployment/jobs -n hub'] }),

    L({ id: 's251-forbid-latest', num: 'S251', title: 'Pin the image, then forbid `:latest` for the namespace', diff: 'Expert', track: ['CKS', 'CKAD'], domain: 'Security', time: '15 min', ns: 'pin',
      story: 'Deployment `site` in `pin` runs `nginx:latest`, so two nodes can run different builds. Pin it to `nginx:1.25`, then make the cluster itself refuse any Deployment in `pin` whose image ends in `:latest`: a ValidatingAdmissionPolicy `no-latest` and a binding that **denies** in namespace `pin`.',
      caution: 'Pin first: a policy created while the live Deployment violates it does not fail the Deployment, but its next update will. Tag-based policies cannot see digests: `:latest` is only one of the unpinned forms.',
      setup: [NSY('pin'), D('site', 'pin', 'nginx:latest', 1)],
      tasks: [
        T('`site` runs the pinned tag `nginx:1.25` and is Ready', ['`kubectl set image deployment/site site=nginx:1.25 -n pin`'], [{ t: 'jp', ref: 'deploy/site', ns: 'pin', path: '.spec.template.spec.containers[0].image', eq: 'nginx:1.25' }, { t: 'podsReady', ns: 'pin', sel: 'app=site', min: 1 }]),
        T('A policy and a Deny binding exist', ['`kubectl explain validatingadmissionpolicy.spec.validations`', 'Expression: `object.spec.template.spec.containers.all(c, !c.image.endsWith(":latest"))`', 'Binding: `validationActions: ["Deny"]`, namespaceSelector on `kubernetes.io/metadata.name: pin`.'], [{ t: 'exists', ref: 'validatingadmissionpolicy/no-latest' }, { t: 'probe', cmd: 'kubectl get validatingadmissionpolicybinding -o name', re: 'binding|no-latest' }]),
        T('A `:latest` Deployment is rejected in `pin`', ['`kubectl -n pin create deployment x --image=nginx:latest` should now fail.'], [{ t: 'probe', cmd: 'kubectl -n pin create deployment probe-latest --image=nginx:latest', fails: true, re: 'denied request' }])],
      solution: ['kubectl set image deployment/site site=nginx:1.25 -n pin',
        'kubectl apply -f - <<EOF\napiVersion: admissionregistration.k8s.io/v1\nkind: ValidatingAdmissionPolicy\nmetadata:\n  name: no-latest\nspec:\n  failurePolicy: Fail\n  matchConstraints:\n    resourceRules:\n    - apiGroups: ["apps"]\n      apiVersions: ["v1"]\n      operations: ["CREATE", "UPDATE"]\n      resources: ["deployments"]\n  validations:\n  - expression: "object.spec.template.spec.containers.all(c, !c.image.endsWith(\':latest\'))"\n    message: "images must not use the latest tag"\nEOF',
        'kubectl apply -f - <<EOF\napiVersion: admissionregistration.k8s.io/v1\nkind: ValidatingAdmissionPolicyBinding\nmetadata:\n  name: no-latest-pin\nspec:\n  policyName: no-latest\n  validationActions: ["Deny"]\n  matchResources:\n    namespaceSelector:\n      matchLabels:\n        kubernetes.io/metadata.name: pin\nEOF'] }),

    L({ id: 's252-rotate-immutable-secret', num: 'S252', title: 'Rotate an immutable Secret by name (v1 → v2)', diff: 'Advanced', track: ['CKAD', 'CKA'], domain: 'Configuration', time: '10 min', ns: 'vault',
      story: 'Secret `db-v1` is **immutable** and holds the old database password. Deployment `api` in `vault` reads it through `secretKeyRef`. Rotate to the new password `n3w-pass`: create `db-v2` (also immutable) with key `password`, point the Deployment at it, and keep the pods Ready. `db-v1` stays until the rollout is proven.',
      caution: 'An immutable Secret cannot be edited at all, which is the point: it forces a new name, so a rollout (and a rollback) is explicit.',
      setup: [NSY('vault'), Y('apiVersion: v1', 'kind: Secret', 'metadata:', '  name: db-v1', '  namespace: vault', 'immutable: true', 'stringData:', '  password: old-pass'), D('api', 'vault', 'nginx:1.25', 1, '        env:\n        - name: DB_PASSWORD\n          valueFrom:\n            secretKeyRef:\n              name: db-v1\n              key: password\n')],
      tasks: [
        T('`db-v2` exists, is immutable, and has the new password', ['`kubectl create secret generic db-v2 --from-literal=password=n3w-pass -n vault`', 'Set `immutable: true` with `kubectl patch secret db-v2 -n vault -p \'{"immutable":true}\'`'], [{ t: 'jp', ref: 'secret/db-v2', ns: 'vault', path: '.immutable', eq: 'true' }, { t: 'probe', cmd: 'kubectl get secret db-v2 -n vault -o jsonpath={.data.password}', re: 'bjN3LXBhc3M' }]),
        T('The Deployment reads `db-v2` and is Ready; `db-v1` still exists', ['`kubectl set env` cannot switch a secretKeyRef name; patch the env entry.', '`kubectl rollout status deployment/api -n vault`'], [{ t: 'jp', ref: 'deploy/api', ns: 'vault', path: '.spec.template.spec.containers[0].env[0].valueFrom.secretKeyRef.name', eq: 'db-v2' }, { t: 'podsReady', ns: 'vault', sel: 'app=api', min: 1 }, { t: 'exists', ref: 'secret/db-v1', ns: 'vault' }])],
      solution: ['kubectl create secret generic db-v2 --from-literal=password=n3w-pass -n vault', 'kubectl patch secret db-v2 -n vault -p \'{"immutable":true}\'', 'kubectl patch deploy api -n vault --type=json -p \'[{"op":"replace","path":"/spec/template/spec/containers/0/env/0/valueFrom/secretKeyRef/name","value":"db-v2"}]\'', 'kubectl rollout status deployment/api -n vault'] }),

    // ── Two-stage "why did it come back" labs ──
    L({ id: 's253-came-back-source-of-truth', num: 'S253', title: 'It came back: the release job re-applies the bad image', diff: 'Advanced', track: ['CKA', 'CKAD'], domain: 'Troubleshooting', time: '15 min', ns: 'rel',
      story: 'Deployment `orders` in `rel` runs `nginx:1.255`, a tag that does not exist. Get it healthy.',
      caution: 'If a fix does not stay fixed, something else is writing the field. Look for the controller, job or pipeline that owns the value before fixing it a second time.',
      setup: [NSY('rel'), D('orders', 'rel', 'nginx:1.255', 2)],
      tasks: [T('`orders` is Ready', ['`kubectl get pods -n rel`: ErrImagePull.', '`kubectl set image deployment/orders orders=nginx:1.25 -n rel`'], [{ t: 'podsReady', ns: 'rel', sel: 'app=orders', min: 2 }])],
      solution: ['kubectl set image deployment/orders orders=nginx:1.25 -n rel'],
      stage2: {
        reveal: 'It is healthy, but ten minutes later the page fires again: `orders` is back on the bad tag. Something re-applied it. A CronJob `release-sync` copies the image from ConfigMap `release-manifest` into the Deployment every few minutes.',
        apply: [Y('apiVersion: v1', 'kind: ConfigMap', 'metadata:', '  name: release-manifest', '  namespace: rel', 'data:', '  IMAGE: nginx:1.255'), Y('apiVersion: batch/v1', 'kind: CronJob', 'metadata:', '  name: release-sync', '  namespace: rel', 'spec:', '  schedule: "*/5 * * * *"', '  jobTemplate:', '    spec:', '      template:', '        spec:', '          restartPolicy: Never', '          containers:', '          - name: sync', '            image: bitnami/kubectl:1.30', '            command: ["sh", "-c", "kubectl set image deployment/orders orders=$IMAGE"]', '            envFrom:', '            - configMapRef:', '                name: release-manifest')],
        applyCmds: ['kubectl set image deployment/orders orders=nginx:1.255 -n rel'],
        tasks: [T('Fix the source of truth, then the Deployment', ['`kubectl get cronjob -n rel -o yaml`: it reads `IMAGE` from a ConfigMap.', '`kubectl patch configmap release-manifest -n rel -p \'{"data":{"IMAGE":"nginx:1.25"}}\'`', 'Then set the image again; fixing only the Deployment would be undone at the next run.'], [{ t: 'jp', ref: 'cm/release-manifest', ns: 'rel', path: '.data.IMAGE', eq: 'nginx:1.25' }, { t: 'jp', ref: 'deploy/orders', ns: 'rel', path: '.spec.template.spec.containers[0].image', eq: 'nginx:1.25' }, { t: 'podsReady', ns: 'rel', sel: 'app=orders', min: 2 }])],
        solution: ['kubectl patch configmap release-manifest -n rel -p \'{"data":{"IMAGE":"nginx:1.25"}}\'', 'kubectl set image deployment/orders orders=nginx:1.25 -n rel'] } }),

    L({ id: 's254-came-back-hpa', num: 'S254', title: 'It came back: the autoscaler undoes the manual scale', diff: 'Advanced', track: ['CKA', 'CKAD'], domain: 'Workloads', time: '12 min', ns: 'scale',
      story: 'Deployment `api` in `scale` runs 2 replicas and a launch is starting: scale it to 6 and make sure all six are Ready.',
      caution: 'Scaling by hand a workload that has an HPA is a request the HPA may overrule. Change the autoscaler bounds, or remove the autoscaler on purpose.',
      setup: [NSY('scale'), D('api', 'scale', 'nginx:1.25', 2, '        resources:\n          requests:\n            cpu: 100m\n')],
      tasks: [T('`api` runs 6 Ready replicas', ['`kubectl scale deployment/api --replicas=6 -n scale`'], [{ t: 'podsReady', ns: 'scale', sel: 'app=api', min: 6 }])],
      solution: ['kubectl scale deployment/api --replicas=6 -n scale'],
      stage2: {
        reveal: 'Six replicas ran for a while, then the count dropped to 3 again. A HorizontalPodAutoscaler `api` (min 2, max 3) was added by the platform team and now owns the replica count.',
        apply: [Y('apiVersion: autoscaling/v2', 'kind: HorizontalPodAutoscaler', 'metadata:', '  name: api', '  namespace: scale', 'spec:', '  scaleTargetRef:', '    apiVersion: apps/v1', '    kind: Deployment', '    name: api', '  minReplicas: 2', '  maxReplicas: 3', '  metrics:', '  - type: Resource', '    resource:', '      name: cpu', '      target:', '        type: Utilization', '        averageUtilization: 50')],
        tasks: [T('The HPA allows 6 to 10 replicas and `api` is back at 6 Ready', ['`kubectl get hpa -n scale`: max is 3.', '`kubectl patch hpa api -n scale -p \'{"spec":{"minReplicas":6,"maxReplicas":10}}\'`', 'Then scale to 6 if needed.'], [{ t: 'jp', ref: 'hpa/api', ns: 'scale', path: '.spec.minReplicas', eq: '6' }, { t: 'jp', ref: 'hpa/api', ns: 'scale', path: '.spec.maxReplicas', eq: '10' }, { t: 'podsReady', ns: 'scale', sel: 'app=api', min: 6 }])],
        solution: ['kubectl patch hpa api -n scale -p \'{"spec":{"minReplicas":6,"maxReplicas":10}}\'', 'kubectl scale deployment/api --replicas=6 -n scale'] } }),

    L({ id: 's255-came-back-pipeline-file', num: 'S255', title: 'It came back: the pipeline re-applies the stale manifest', diff: 'Advanced', track: ['CKAD', 'CKA'], domain: 'Troubleshooting', time: '12 min', ns: 'pipe',
      story: 'Deployment `orders` in `pipe` is stuck on a bad image (`nginx:1.255`). Fix the live Deployment so both replicas are Ready.',
      caution: 'A live hotfix that is not committed to the source file is a loan: the next pipeline run collects it. Fix the file, then apply it.',
      files: [{ path: '/home/student/manifests/orders.yaml', content: MANIFEST }],
      setup: [NSY('pipe'), MANIFEST],
      tasks: [T('`orders` is Ready', ['`kubectl set image deployment/orders orders=nginx:1.25 -n pipe`'], [{ t: 'podsReady', ns: 'pipe', sel: 'app=orders', min: 2 }])],
      solution: ['kubectl set image deployment/orders orders=nginx:1.25 -n pipe'],
      stage2: {
        reveal: 'The pipeline ran and applied `/home/student/manifests/orders.yaml` as it does on every merge. The hotfix was overwritten and `orders` is broken again.',
        applyCmds: ['kubectl apply -f /home/student/manifests/orders.yaml'],
        tasks: [T('Fix the manifest file, then apply it', ['`grep image /home/student/manifests/orders.yaml`', '`sed -i s/nginx:1.255/nginx:1.25/ /home/student/manifests/orders.yaml`', '`kubectl apply -f /home/student/manifests/orders.yaml`'], [{ t: 'file', path: '/home/student/manifests/orders.yaml', has: 'image: nginx:1.25' }, { t: 'jp', ref: 'deploy/orders', ns: 'pipe', path: '.spec.template.spec.containers[0].image', eq: 'nginx:1.25' }, { t: 'podsReady', ns: 'pipe', sel: 'app=orders', min: 2 }])],
        solution: ['sed -i \'s/nginx:1.255/nginx:1.25/\' /home/student/manifests/orders.yaml', 'kubectl apply -f /home/student/manifests/orders.yaml'] } })
  ]);
  if (KL.COMP) KL.COMP.add({
    's244-pv-retain-released': 'cka-pv cka-reclaim', 's245-legacy-master-selector': 'cka-sched cka-node', 's246-no-longlived-token': 'cks-sa ckad-sa', 's247-ingress-three-faults': 'cka-ingress ckad-ingress cka-config',
    's248-audit-api-flood': 'cks-auditlog', 's249-node-autoupdate-plan': 'cka-upgrade cka-node', 's250-registry-rate-limit': 'cka-pod ckad-image ckad-secret', 's251-forbid-latest': 'cks-vap cks-supply ckad-image',
    's252-rotate-immutable-secret': 'ckad-secret cka-config', 's253-came-back-source-of-truth': 'cka-logs ckad-debug ckad-deploy', 's254-came-back-hpa': 'cka-hpa cka-deploy', 's255-came-back-pipeline-file': 'ckad-deploy ckad-debug'
  });
})(typeof window !== 'undefined' ? window : globalThis);
