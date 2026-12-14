/* Capstone incidents S240–S243: each has three or four faults at once, in the order a real page unfolds. About 20–25 minutes each.
   Original scenarios, not exam questions. Marked simOnly: verified in the simulator, not on a real cluster. */
(function (root) {
  'use strict';
  var KL = root.KL = root.KL || {}, Labs = KL.Labs || require('../labs-engine.js');
  function T(title, hints, assert, desc) { return { id: '', title: title, desc: desc || '', hints: hints, assert: assert }; }
  function L(o) { o.tasks.forEach(function (t, i) { t.id = String(i + 1); }); o.curriculum = true; o.simOnly = true; o.incident = true; return o; }
  function Y() { return Array.prototype.slice.call(arguments).join('\n') + '\n'; }
  function NSY(n) { return Y('apiVersion: v1', 'kind: Namespace', 'metadata:', '  name: ' + n); }
  var D = Labs.y.dep, P = Labs.y.pod, SLEEP = '    command: ["sleep", "3600"]\n';
  var IMG = 'spec.template.spec.containers[0].image'.replace(/^/, '.');

  Labs.register([
    // ── S240 checkout is down: image + selector + NetworkPolicy ──
    L({ id: 's240-incident-checkout-down', num: 'S240', title: 'Incident: checkout is down (three faults)', diff: 'Expert', track: ['CKA', 'CKAD'], domain: 'Incident', time: '25 min', ns: 'store',
      story: 'The pager says **checkout** is failing in `store`. A release went out an hour ago and a network hardening change went out after it. Customers (pod `web`, label `role=web`) cannot reach `checkout:80`, and the Deployment has no healthy pods. Fix it in the order the evidence leads you, change as little as you can, and do not delete the NetworkPolicy: the `intruder` pod must stay blocked while `web` is allowed.',
      caution: 'Three things are wrong at once and fixing the first one reveals the next. Check pods, then endpoints, then policy, in that order; each answer lives in a different command. Deleting the NetworkPolicy would end the page and open the door for everyone.',
      constraint: { text: 'The NetworkPolicy `lockdown` must still exist.', assert: [{ t: 'exists', ref: 'networkpolicy/lockdown', ns: 'store' }] },
      setup: [NSY('store'), D('checkout', 'store', 'nginx:1.255', 2),
        Y('apiVersion: v1', 'kind: Service', 'metadata:', '  name: checkout', '  namespace: store', 'spec:', '  selector:', '    app: chekout', '  ports:', '  - port: 80', '    targetPort: 80'),
        Y('apiVersion: networking.k8s.io/v1', 'kind: NetworkPolicy', 'metadata:', '  name: lockdown', '  namespace: store', 'spec:', '  podSelector:', '    matchLabels:', '      app: checkout', '  policyTypes: [Ingress]'),
        P('web', 'store', 'busybox:1.36', { role: 'web' }, SLEEP), P('intruder', 'store', 'busybox:1.36', { role: 'intruder' }, SLEEP)],
      tasks: [
        T('`checkout` has 2 Ready pods', ['`kubectl get pods -n store` shows ErrImagePull. `kubectl describe pod` names the tag that does not exist.', '`kubectl set image deploy/checkout checkout=nginx:1.25 -n store`'], [{ t: 'podsReady', ns: 'store', sel: 'app=checkout', min: 2 }]),
        T('Service `checkout` selects the pods', ['`kubectl get endpoints checkout -n store` is empty while pods are Ready: the selector does not match.', 'Compare `kubectl get svc checkout -o wide` with `kubectl get pods --show-labels`.'], [{ t: 'jp', ref: 'service/checkout', ns: 'store', path: '.spec.selector.app', eq: 'checkout' }]),
        T('`web` can reach `checkout:80` and `intruder` still cannot', ['Pods and endpoints are fine, yet the request times out: a NetworkPolicy selects `checkout` and allows nothing in.', 'Add an ingress rule from `role=web` on TCP 80 to `lockdown`. A rule that allows every pod (`from: [{}]`) would let intruder in too: match the label.'], [{ t: 'curl', ns: 'store', from: 'web', to: 'checkout:80' }, { t: 'curl', ns: 'store', from: 'intruder', to: 'checkout:80', ok: false }])
      ],
      solution: ['kubectl get pods -n store', 'kubectl set image deploy/checkout checkout=nginx:1.25 -n store', 'kubectl get endpoints checkout -n store', `kubectl patch svc checkout -n store -p '{"spec":{"selector":{"app":"checkout"}}}'`,
        'kubectl apply -f - <<EOF\napiVersion: networking.k8s.io/v1\nkind: NetworkPolicy\nmetadata:\n  name: lockdown\n  namespace: store\nspec:\n  podSelector:\n    matchLabels:\n      app: checkout\n  policyTypes: [Ingress]\n  ingress:\n  - from:\n    - podSelector:\n        matchLabels:\n          role: web\n    ports:\n    - protocol: TCP\n      port: 80\nEOF',
        'kubectl exec -n store web -- wget -qO- -T 2 checkout'] }),

    // ── S241 night deploy: stuck rollout + quota ──
    L({ id: 's241-incident-night-deploy', num: 'S241', title: 'Incident: the night deploy that stalled', diff: 'Expert', track: ['CKA', 'CKAD'], domain: 'Incident', time: '25 min', ns: 'night',
      story: '`api` in `night` runs 3 replicas on `nginx:1.24`. A deploy to `nginx:1.99-bad` stalled with a pod in ImagePullBackOff. The namespace quota allows 4 pods, so the rollout cannot surge past it. Bring service back first (roll back), record why, then ship the **good** upgrade to `nginx:1.26` with all 3 pods Ready and the `deploy` rollout complete. Do not raise the quota.',
      caution: 'Roll back before you debug: the old pods are still serving. A rollback is a change too, so write down what you did. Raising the quota to make the stuck rollout "fit" would hide the real fault, a tag that does not exist.',
      constraint: { text: 'ResourceQuota `pods-cap` must still allow 4 pods.', assert: [{ t: 'jp', ref: 'resourcequota/pods-cap', ns: 'night', path: '.spec.hard.pods', eq: '4' }] },
      setup: [NSY('night'), Y('apiVersion: v1', 'kind: ResourceQuota', 'metadata:', '  name: pods-cap', '  namespace: night', 'spec:', '  hard:', '    pods: "4"'), D('api', 'night', 'nginx:1.24', 3)],
      setupCmds: ['kubectl set image deployment/api api=nginx:1.99-bad -n night'],
      tasks: [
        T('The bad rollout is rolled back and 3 pods are Ready', ['`kubectl rollout history deployment/api -n night`', '`kubectl rollout undo deployment/api -n night`'], [{ t: 'jp', ref: 'deploy/api', ns: 'night', path: '.spec.template.spec.containers[0].image', ne: 'nginx:1.99-bad' }, { t: 'podsReady', ns: 'night', sel: 'app=api', min: 3 }]),
        T('`api` runs `nginx:1.26` with exactly 3 Ready pods', ['`kubectl set image deployment/api api=nginx:1.26 -n night`, then `kubectl rollout status`.', 'The quota allows 4 pods, so a surge of one pod fits.'], [{ t: 'jp', ref: 'deploy/api', ns: 'night', path: '.spec.template.spec.containers[0].image', eq: 'nginx:1.26' }, { t: 'podsReady', ns: 'night', sel: 'app=api', min: 3, max: 3 }, { t: 'noQuotaErr', ns: 'night' }]),
        T('The change is recorded on the Deployment', ['`kubectl annotate deployment/api -n night kubernetes.io/change-cause="upgrade to nginx:1.26 after rolling back nginx:1.99-bad"`', 'It shows in `kubectl rollout history` for whoever is on call next.'], [{ t: 'jp', ref: 'deploy/api', ns: 'night', path: '.metadata.annotations.kubernetes\\.io/change-cause', re: '1\\.26' }])
      ],
      solution: ['kubectl rollout history deployment/api -n night', 'kubectl rollout undo deployment/api -n night', 'kubectl set image deployment/api api=nginx:1.26 -n night', 'kubectl rollout status deployment/api -n night', 'kubectl annotate deployment/api -n night kubernetes.io/change-cause="upgrade to nginx:1.26 after rolling back nginx:1.99-bad" --overwrite'] }),

    // ── S242 data tier: PVC + secret key ──
    L({ id: 's242-incident-data-tier', num: 'S242', title: 'Incident: the reporting tier will not start', diff: 'Expert', track: ['CKA', 'CKAD'], domain: 'Incident', time: '22 min', ns: 'reports',
      story: '`report` in `reports` has one Pending pod: its claim `report-data` asks for a StorageClass that does not exist. Once that is fixed, the container fails to start because it reads `DB_PASSWORD` from Secret `report-db`, key `password`, and the Secret holds the value under a different key. Fix both so `report` is Ready, keeping the Secret\'s existing value (do not invent a new password).',
      caution: 'A claim\'s spec cannot be edited after creation: delete and recreate it. Recreating loses nothing here because nothing has been written, but on a real cluster check the reclaim policy and whether the volume holds data first. Never paste a new secret value to make an error go away; copy the one that is there.',
      setup: [NSY('reports'), Y('apiVersion: v1', 'kind: PersistentVolumeClaim', 'metadata:', '  name: report-data', '  namespace: reports', 'spec:', '  storageClassName: fast', '  accessModes: [ReadWriteOnce]', '  resources:', '    requests:', '      storage: 1Gi'),
        Y('apiVersion: v1', 'kind: Secret', 'metadata:', '  name: report-db', '  namespace: reports', 'stringData:', '  pass: s3cr3t-value'),
        D('report', 'reports', 'nginx:1.25', 1, '        env:\n        - name: DB_PASSWORD\n          valueFrom:\n            secretKeyRef:\n              name: report-db\n              key: password\n        volumeMounts:\n        - {name: d, mountPath: /data}\n', '      volumes:\n      - name: d\n        persistentVolumeClaim:\n          claimName: report-data\n')],
      tasks: [
        T('`report-data` uses the `standard` StorageClass and is Bound', ['`kubectl describe pvc report-data -n reports`: the event says the class was not found. `kubectl get storageclass`', 'Delete the claim and apply it again with `storageClassName: standard`.'], [{ t: 'jp', ref: 'pvc/report-data', ns: 'reports', path: '.spec.storageClassName', eq: 'standard' }, { t: 'jp', ref: 'pvc/report-data', ns: 'reports', path: '.status.phase', eq: 'Bound' }]),
        T('Secret `report-db` has a `password` key with the original value', ['`kubectl describe pod` names the missing key. `kubectl get secret report-db -n reports -o jsonpath=\'{.data}\'` shows `pass`.', 'Recreate the Secret with both keys, or add `password` with the same value. Secret data is base64: `czNjcjN0LXZhbHVl` is the value.'], [{ t: 'jp', ref: 'secret/report-db', ns: 'reports', path: '.data.password', eq: 'czNjcjN0LXZhbHVl' }]),
        T('`report` is Ready', ['Pods retry on their own; if the pod is stuck, `kubectl rollout restart deploy/report -n reports`.'], [{ t: 'podsReady', ns: 'reports', sel: 'app=report', min: 1 }])
      ],
      solution: ['kubectl get storageclass', 'kubectl delete pvc report-data -n reports --wait=false',
        'kubectl apply -f - <<EOF\napiVersion: v1\nkind: PersistentVolumeClaim\nmetadata:\n  name: report-data\n  namespace: reports\nspec:\n  storageClassName: standard\n  accessModes: [ReadWriteOnce]\n  resources:\n    requests:\n      storage: 1Gi\nEOF',
        `kubectl patch secret report-db -n reports -p '{"data":{"password":"czNjcjN0LXZhbHVl"}}'`, 'kubectl rollout restart deploy/report -n reports', 'kubectl get pods -n reports'] }),

    // ── S243 node trouble: cordon + selector + taint ──
    L({ id: 's243-incident-node-trouble', num: 'S243', title: 'Incident: work stopped landing after maintenance', diff: 'Expert', track: ['CKA'], domain: 'Incident', time: '22 min', ns: 'jobs',
      story: 'After maintenance, `batch` in `jobs` (3 replicas) has Pending pods. It needs a node labelled `pool=batch`, and the only node meant for it, `worker2`, was left **cordoned** and **tainted** `maintenance=true:NoSchedule`, and nobody added the label. Make `batch` run 3 Ready pods on `worker2` without removing the nodeSelector and without touching `worker1`.',
      caution: 'Cordon and taint look similar and are not: cordon marks the node unschedulable, a taint keeps out pods that do not tolerate it. Remove both only when the maintenance is really over, and only on the node you were asked about. Adding a toleration to the workload is the right move when the taint should stay.',
      setup: [NSY('jobs'), D('batch', 'jobs', 'nginx:1.25', 3, '', '      nodeSelector:\n        pool: batch\n')],
      setupCmds: ['kubectl cordon worker2', 'kubectl taint nodes worker2 maintenance=true:NoSchedule'],
      tasks: [
        T('`worker2` carries the label `pool=batch`', ['`kubectl describe pod` says no node matches the selector. `kubectl get nodes --show-labels`', '`kubectl label node worker2 pool=batch`'], [{ t: 'jp', ref: 'node/worker2', path: '.metadata.labels.pool', eq: 'batch' }]),
        T('`worker2` is schedulable again', ['`kubectl get nodes` shows SchedulingDisabled.', '`kubectl uncordon worker2`'], [{ t: 'nodeCordoned', node: 'worker2', v: false }]),
        T('`batch` tolerates the maintenance taint (the taint stays)', ['`kubectl describe node worker2 | grep -i taint`', 'Add a toleration for `maintenance=true:NoSchedule` to the Deployment pod template. Do not remove the taint.'], [{ t: 'jp', ref: 'deploy/batch', ns: 'jobs', path: '.spec.template.spec.tolerations[0].key', eq: 'maintenance' }, { t: 'jp', ref: 'node/worker2', path: '.spec.taints[0].key', eq: 'maintenance' }]),
        T('`batch` has 3 Ready pods and all of them are on `worker2`', ['`kubectl get pods -n jobs -o wide`'], [{ t: 'podsReady', ns: 'jobs', sel: 'app=batch', min: 3 }])
      ],
      solution: ['kubectl get nodes --show-labels', 'kubectl label node worker2 pool=batch', 'kubectl uncordon worker2', 'kubectl describe node worker2',
        `kubectl patch deploy batch -n jobs --type=json -p '[{"op":"add","path":"/spec/template/spec/tolerations","value":[{"key":"maintenance","operator":"Equal","value":"true","effect":"NoSchedule"}]}]'`, 'kubectl get pods -n jobs -o wide'] })
  ]);
  if (KL.COMP) KL.COMP.add({ 's240-incident-checkout-down': 'cka-logs cka-svc cka-netpol ckad-debug', 's241-incident-night-deploy': 'cka-deploy ckad-deploy cka-quota', 's242-incident-data-tier': 'cka-pv cka-sc ckad-secret', 's243-incident-node-trouble': 'cka-sched cka-node' });
})(typeof window !== 'undefined' ? window : globalThis);
