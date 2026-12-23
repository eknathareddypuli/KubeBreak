/* Trainers, three more tabs: incident replays (read the evidence, choose the next move), command ladders (type each rung, the goal grows)
   and security reading drills (mark the risky lines in a manifest). Original scenarios written for this app; not exam questions.
   All answers are checked in the browser; results feed the same "touch the day" streak as the other trainers. Nothing leaves this device. */
(function () {
  'use strict';
  var KL = window.KL = window.KL || {};
  function esc(s) { return String(s).replace(/[&<>"]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]; }); }
  function $(i) { return document.getElementById(i); }
  var KEY = 'kubebreak:trainers2';
  function load() { try { return JSON.parse(localStorage.getItem(KEY)) || {}; } catch (e) { return {}; } }
  function save(d) { try { localStorage.setItem(KEY, JSON.stringify(d)); } catch (e) { /* ignore */ } }
  function touch() { try { KL.store && KL.store.touchDay && KL.store.touchDay(); } catch (e) { /* ignore */ } }
  function redraw() { if (KL.trainers && KL.trainers.draw) KL.trainers.draw(); }

  // ───────────────────────── data ─────────────────────────
  // incident: steps of {ev: evidence, q, opts, ans, exp}
  KL.incidents = [
    { id: 'i1', title: 'Checkout returns 503 after a deploy', intro: 'A new version of `web` was rolled out ten minutes ago. Customers see 503. Nobody has touched anything since.', steps: [
      { ev: '$ kubectl get pods -n shop\nNAME         READY   STATUS    RESTARTS   AGE\nweb-7d9-abc  0/1     Running   0          9m\nweb-7d9-def  0/1     Running   0          9m', q: 'Both pods are Running but not Ready. What do you do first?', opts: ['Delete both pods so they restart', 'kubectl describe pod web-7d9-abc and read the events', 'Scale the Deployment to 6', 'Delete the Service and recreate it'], ans: 1, exp: 'Running means the container started; Ready means the readiness probe passes. The events say why it does not. Restarting or scaling would only repeat the failure.' },
      { ev: 'Events:\n  Warning  Unhealthy  Readiness probe failed: HTTP probe failed with statuscode: 404\nProbe: http-get http://:8080/healthz\nApp log: GET /health 200', q: 'What is the smallest correct fix?', opts: ['Remove the readiness probe', 'Point the probe at /health, the path the app serves', 'Raise initialDelaySeconds to 300', 'Give the pods more CPU'], ans: 1, exp: 'The app answers 200 on /health and 404 on /healthz. Removing the probe sends traffic to pods that might be broken; a longer delay would not change a 404.' },
      { ev: '$ kubectl patch deploy web -n shop --type=json -p \'[{"op":"replace","path":"/spec/template/spec/containers/0/readinessProbe/httpGet/path","value":"/health"}]\'\ndeployment.apps/web patched', q: 'How do you confirm customers are served again?', opts: ['Nothing more is needed', 'kubectl rollout status deploy/web -n shop, then kubectl get endpoints web -n shop', 'kubectl get nodes', 'Restart the kubelet'], ans: 1, exp: 'A patch starts a new rollout. Wait for it, then check that the Service lists endpoints: that is the list traffic actually uses.' }] },
    { id: 'i2', title: 'New pods stay Pending after the weekend', intro: 'A scale-up from 3 to 6 replicas left three pods Pending. The nodes look healthy.', steps: [
      { ev: '$ kubectl get pods -n api\napi-5c-1 1/1 Running\napi-5c-2 1/1 Running\napi-5c-3 1/1 Running\napi-5c-4 0/1 Pending\napi-5c-5 0/1 Pending\napi-5c-6 0/1 Pending', q: 'Pending with no node. Which command explains it?', opts: ['kubectl logs api-5c-4', 'kubectl describe pod api-5c-4 (read the Events)', 'kubectl exec api-5c-4 -- sh', 'kubectl top pod'], ans: 1, exp: 'A pod that was never placed has no container and no logs. The scheduler writes its reason as an event on the pod.' },
      { ev: 'Events:\n  Warning  FailedScheduling  0/3 nodes are available: 3 Insufficient cpu.\nRequests: cpu 2 (each pod)\n$ kubectl describe node worker1 | grep -A4 Allocated\n  cpu 3600m (90%)', q: 'What is the real cause, and a sensible first fix?', opts: ['The scheduler is down; restart it', 'Each pod asks for 2 CPUs and the nodes are nearly full; lower the request to what the app needs or add capacity', 'Delete the other three pods', 'Taint the nodes'], ans: 1, exp: 'Scheduling is based on requests, not on live usage. A message naming "Insufficient cpu" is the scheduler working. Measure real usage, then right-size the request or add a node.' }] },
    { id: 'i3', title: 'A pod restarts every few minutes', intro: 'The `report` pod keeps restarting. Its logs are empty after each restart.', steps: [
      { ev: '$ kubectl get pod report-0\nNAME       READY STATUS            RESTARTS\nreport-0   0/1   CrashLoopBackOff  7', q: 'The current container has no log yet. What do you read?', opts: ['kubectl logs report-0 --previous, and describe for the last state', 'kubectl delete pod report-0', 'kubectl get svc', 'kubectl rollout undo'], ans: 0, exp: 'The container that crashed is gone; --previous reads its log, and describe shows the last state and exit code.' },
      { ev: 'Last State: Terminated\n  Reason: OOMKilled\n  Exit Code: 137\nLimits: memory 128Mi', q: 'What does this tell you?', opts: ['The node ran out of disk', 'The container went over its 128Mi memory limit and was killed', 'The image is missing', 'The liveness probe failed'], ans: 1, exp: 'Exit code 137 with reason OOMKilled means the kernel killed it for exceeding its memory limit.' },
      { ev: '$ kubectl top pod report-0\nreport-0   80m   121Mi (just before it is killed)', q: 'Choose the fix.', opts: ['Remove the memory limit', 'Raise the limit with headroom (for example 256Mi) and set a matching request', 'Set the limit to 1Mi', 'Add a liveness probe'], ans: 1, exp: 'The app peaks near the limit. Give it headroom and a request that matches normal use; removing limits lets one pod starve a node.' }] },
    { id: 'i4', title: 'The Service answers nobody', intro: 'Requests to `http://orders` time out from inside the cluster. The pods are Ready.', steps: [
      { ev: '$ kubectl get endpoints orders\nNAME     ENDPOINTS   AGE\norders   <none>      3d', q: 'What does an empty endpoints list point at?', opts: ['The Service selector matches no Ready pod', 'DNS is broken cluster-wide', 'The nodes are out of IPs', 'etcd is down'], ans: 0, exp: 'Endpoints are built from pods whose labels match the Service selector and that are Ready. None means a label mismatch or no Ready pods.' },
      { ev: '$ kubectl get svc orders -o jsonpath=\'{.spec.selector}\'\n{"app":"order"}\n$ kubectl get pods --show-labels\norders-6b  1/1 Running  app=orders', q: 'What is wrong and where do you fix it?', opts: ['The pod label should be changed; it is in the Service', 'The selector says app=order, the pods say app=orders; correct the Service selector', 'Add a NetworkPolicy', 'Recreate the namespace'], ans: 1, exp: 'One missing letter. Fix the Service selector (the narrowest change) and the endpoints appear within moments.' }] },
    { id: 'i5', title: 'A database claim never binds', intro: 'The StatefulSet `db-0` is Pending after a migration to a new storage class.', steps: [
      { ev: '$ kubectl get pvc\ndata-db-0   Pending   fast-ssd\n$ kubectl describe pvc data-db-0\n  Warning  ProvisioningFailed  storageclass.storage.k8s.io "fast-ssd" not found', q: 'What do you check?', opts: ['kubectl get storageclass', 'kubectl get nodes', 'kubectl get ingress', 'kubectl get quota'], ans: 0, exp: 'The claim names a StorageClass; the event says it does not exist. List what does exist.' },
      { ev: '$ kubectl get storageclass\nstandard (default)   rancher.io/local-path\nfast                 rancher.io/local-path', q: 'The class is called `fast`. How do you correct the claim?', opts: ['Edit the PVC storageClassName in place', 'A PVC\'s storageClassName is immutable: delete the unbound claim and recreate the StatefulSet claim template with `fast`', 'Rename the StorageClass', 'Add a PV by hand with any name'], ans: 1, exp: 'Most PVC fields cannot change after creation. Because this claim never bound, deleting it loses nothing; fix the volumeClaimTemplate so new claims use the right class.' }] },
    { id: 'i6', title: 'Calls to the database time out after a security change', intro: 'A NetworkPolicy was added to protect `db`. Now `api` cannot connect; `curl` hangs instead of printing an error.', steps: [
      { ev: '$ kubectl exec api-0 -- nc -zv db 5432\n(hangs, then: timed out)', q: 'A hang rather than "refused". What does that suggest?', opts: ['The port is closed on the pod', 'Traffic is being silently dropped, typically by a NetworkPolicy', 'The image is wrong', 'DNS returned no answer'], ans: 1, exp: 'A closed port answers "connection refused". Silent drops that look like hangs are the signature of a policy or firewall.' },
      { ev: '$ kubectl get netpol -n data -o yaml (trimmed)\nspec:\n  podSelector: {matchLabels: {app: db}}\n  policyTypes: [Ingress]\n  ingress:\n  - from:\n    - podSelector: {matchLabels: {app: web}}', q: 'The caller is labelled app=api. Best fix?', opts: ['Delete the NetworkPolicy', 'Add an ingress rule allowing pods labelled app=api on port 5432', 'Label the api pods app=web', 'Make the policy podSelector empty'], ans: 1, exp: 'Add the single allowance you need. Deleting the policy removes the protection; relabelling pods to match is a hidden dependency.' }] }
  ];

  // ladder: rungs of {g: goal, need: [regex strings that must all match the normalised command], ex: an accepted example, tip}
  KL.ladders = [
    { id: 'l1', title: 'Find the pods', ns: 'shop', rungs: [
      { g: 'List the pods in namespace `shop`.', need: ['^kubectl get (pods?|po)\\b', '(-n|--namespace)[ =]shop'], ex: 'kubectl get pods -n shop', tip: 'Namespaces scope almost everything.' },
      { g: 'Same, with node and IP columns.', need: ['^kubectl get (pods?|po)\\b', '(-n|--namespace)[ =]shop', '(-o|--output)[ =]wide'], ex: 'kubectl get pods -n shop -o wide', tip: '-o wide adds NODE and IP: the first thing to check for a scheduling question.' },
      { g: 'Only pods labelled `app=web`.', need: ['^kubectl get (pods?|po)\\b', '(-n|--namespace)[ =]shop', '(-l|--selector)[ =]app=web'], ex: 'kubectl get pods -n shop -l app=web', tip: 'Selectors are how Services and Deployments find pods too.' },
      { g: 'Only the names of those pods, one per line, nothing else.', need: ['^kubectl get (pods?|po)\\b', '(-l|--selector)[ =]app=web', '(-o|--output)[ =]name'], ex: 'kubectl get pods -n shop -l app=web -o name', tip: '-o name prints pod/name: ideal for loops and xargs.' },
      { g: 'All pods in the namespace, sorted by restart count.', need: ['^kubectl get (pods?|po)\\b', '(-n|--namespace)[ =]shop', '--sort-by[ =]\\S*restartCount'], ex: "kubectl get pods -n shop --sort-by='.status.containerStatuses[0].restartCount'", tip: 'Sorting by restart count surfaces crash-looping pods in one glance.' }] },
    { id: 'l2', title: 'Write YAML fast', ns: 'default', rungs: [
      { g: 'Create a pod `web` running `nginx` (run it).', need: ['^kubectl run web\\b', '--image[ =]nginx'], ex: 'kubectl run web --image=nginx', tip: 'kubectl run is the fastest way to get a pod.' },
      { g: 'Do not create it: print the YAML for that pod.', need: ['^kubectl run web\\b', '--image[ =]nginx', '--dry-run=client', '(-o|--output)[ =]yaml'], ex: 'kubectl run web --image=nginx --dry-run=client -o yaml', tip: '--dry-run=client -o yaml is the exam habit: generate, edit, apply.' },
      { g: 'Print YAML for a Deployment `api` with image `nginx` and 3 replicas, without creating it.', need: ['^kubectl create (deployment|deploy) api\\b', '--image[ =]nginx', '--replicas[ =]3', '--dry-run=client', '(-o|--output)[ =]yaml'], ex: 'kubectl create deployment api --image=nginx --replicas=3 --dry-run=client -o yaml', tip: 'create deployment accepts --replicas on current versions.' },
      { g: 'Expose Deployment `api` as a Service on port 80 (just create it).', need: ['^kubectl expose (deployment|deploy)( |/)api\\b', '--port[ =]80'], ex: 'kubectl expose deployment api --port=80', tip: 'expose reads the selector from the Deployment, so it cannot get it wrong.' }] },
    { id: 'l3', title: 'Debug a crashing pod', ns: 'default', rungs: [
      { g: 'Show the logs of pod `app-1`.', need: ['^kubectl logs (pod/)?app-1\\b'], ex: 'kubectl logs app-1', tip: 'Start with the logs, then the events.' },
      { g: 'The container just crashed: show the logs of the previous container.', need: ['^kubectl logs (pod/)?app-1\\b', '(--previous|-p)\\b'], ex: 'kubectl logs app-1 --previous', tip: 'A restarted container has a fresh, empty log; --previous reads the crashed one.' },
      { g: 'Read the last state, exit code and events of the pod.', need: ['^kubectl describe (pod|po)[ /]app-1\\b'], ex: 'kubectl describe pod app-1', tip: 'Exit code 137 = killed (often OOM); 1 = the app failed.' },
      { g: 'List all events in the namespace, oldest first, sorted by time.', need: ['^kubectl get (events?|ev)\\b', '--sort-by[ =]\\S*lastTimestamp|--sort-by[ =]\\S*creationTimestamp|--sort-by[ =]\\S*metadata'], ex: 'kubectl get events --sort-by=.lastTimestamp', tip: 'Events are not sorted by default.' },
      { g: 'Open a shell in the running pod `app-2`.', need: ['^kubectl exec\\b', '\\bapp-2\\b', '(-it|-ti|-i -t|-t -i)', '(sh|bash)$'], ex: 'kubectl exec -it app-2 -- sh', tip: 'Use sh; many minimal images have no bash.' }] },
    { id: 'l4', title: 'Pull exactly one value', ns: 'default', rungs: [
      { g: 'Print the names of all nodes, space separated, with jsonpath.', need: ['^kubectl get (nodes?|no)\\b', '-o[ =]?jsonpath'], ex: "kubectl get nodes -o jsonpath='{.items[*].metadata.name}'", tip: 'items[*] loops over a list.' },
      { g: 'Print the image of the first container of Deployment `web`.', need: ['^kubectl get (deployment|deploy)[ /]web\\b', '-o[ =]?jsonpath', 'containers\\[0\\]\\.image'], ex: "kubectl get deploy web -o jsonpath='{.spec.template.spec.containers[0].image}'", tip: 'Walk the same path you would see in the YAML.' },
      { g: 'Show pods as a table with columns NAME and NODE using custom-columns.', need: ['^kubectl get (pods?|po)\\b', '-o[ =]?custom-columns', 'NAME', 'NODE'], ex: 'kubectl get pods -o custom-columns=NAME:.metadata.name,NODE:.spec.nodeName', tip: 'custom-columns makes your own table.' },
      { g: 'Print the decoded value of key `password` of Secret `db`.', need: ['^kubectl get secret[ /]db\\b', '-o[ =]?jsonpath', 'password', 'base64( -d| --decode| -D)'], ex: "kubectl get secret db -o jsonpath='{.data.password}' | base64 -d", tip: 'Secrets are base64-encoded, not encrypted.' }] },
    { id: 'l5', title: 'Roll out and roll back', ns: 'shop', rungs: [
      { g: 'Change the image of container `web` in Deployment `web` to `nginx:1.26`.', need: ['^kubectl set image\\b', '(deployment|deploy)[ /]web', 'web=nginx:1\\.26'], ex: 'kubectl set image deployment/web web=nginx:1.26', tip: 'set image is the quickest controlled change.' },
      { g: 'Watch that rollout until it finishes.', need: ['^kubectl rollout status\\b', '(deployment|deploy)[ /]web'], ex: 'kubectl rollout status deployment/web', tip: 'It exits non-zero if the rollout fails: handy in scripts.' },
      { g: 'List the revision history of Deployment `web`.', need: ['^kubectl rollout history\\b', '(deployment|deploy)[ /]web'], ex: 'kubectl rollout history deployment/web', tip: 'Use --revision=N to see what a revision contained.' },
      { g: 'The new version is bad: roll back to the previous revision.', need: ['^kubectl rollout undo\\b', '(deployment|deploy)[ /]web'], ex: 'kubectl rollout undo deployment/web', tip: 'undo creates a new revision that matches the old one.' }] },
    { id: 'l6', title: 'Grant access (RBAC)', ns: 'dev', rungs: [
      { g: 'Create Role `pod-reader` in `dev` allowing get, list and watch on pods.', need: ['^kubectl create role pod-reader\\b', '--verb[ =]\\S*get\\S*list\\S*watch|--verb[ =]\\S*list\\S*get', '--resource[ =]pods?', '(-n|--namespace)[ =]dev'], ex: 'kubectl create role pod-reader --verb=get,list,watch --resource=pods -n dev', tip: 'Roles are namespaced; ClusterRoles are not.' },
      { g: 'Bind it to user `jane` with a RoleBinding named `jane-reads` in `dev`.', need: ['^kubectl create rolebinding jane-reads\\b', '--role[ =]pod-reader', '--user[ =]jane', '(-n|--namespace)[ =]dev'], ex: 'kubectl create rolebinding jane-reads --role=pod-reader --user=jane -n dev', tip: 'A Role grants nothing until it is bound.' },
      { g: 'Check whether `jane` can list pods in `dev`.', need: ['^kubectl auth can-i\\b', '\\blist\\b', '\\bpods?\\b', '--as[ =]jane', '(-n|--namespace)[ =]dev'], ex: 'kubectl auth can-i list pods --as=jane -n dev', tip: 'can-i with --as is how you test RBAC without logging in as someone.' }] }
  ];

  // security drills: lines of [text, risky?, why]
  KL.secDrills = [
    { id: 'p1', title: 'A pod spec', lines: [
      ['apiVersion: v1', 0], ['kind: Pod', 0], ['metadata:', 0], ['  name: tools', 0], ['spec:', 0], ['  hostPID: true', 1, 'Shares the node\'s process namespace: the container can see and signal host processes.'],
      ['  containers:', 0], ['  - name: t', 0], ['    image: ubuntu:latest', 1, 'An unpinned tag changes under you and cannot be audited; pin a version or a digest.'],
      ['    securityContext:', 0], ['      privileged: true', 1, 'A privileged container has almost every host capability: a container escape in one line.'],
      ['      runAsUser: 0', 1, 'Runs as root. Prefer a non-root user and runAsNonRoot: true.'], ['    env:', 0], ['    - name: DB_PASSWORD', 0], ['      value: "hunter2"', 1, 'A literal secret in the manifest ends up in git and in `kubectl get pod -o yaml`. Use a Secret reference.'],
      ['    volumeMounts:', 0], ['    - {name: host, mountPath: /host}', 0], ['  volumes:', 0], ['  - name: host', 0], ['    hostPath: {path: /}', 1, 'Mounts the node\'s whole filesystem into the pod.']] },
    { id: 'p2', title: 'A Role and its binding', lines: [
      ['apiVersion: rbac.authorization.k8s.io/v1', 0], ['kind: ClusterRole', 0], ['metadata:', 0], ['  name: helper', 0], ['rules:', 0], ['- apiGroups: [""]', 0], ['  resources: ["pods", "pods/log"]', 0], ['  verbs: ["get", "list"]', 0],
      ['- apiGroups: [""]', 0], ['  resources: ["secrets"]', 1, 'Read access to Secrets across the cluster exposes every credential, including service-account tokens.'], ['  verbs: ["*"]', 1, 'A wildcard verb includes create, update and delete.'],
      ['---', 0], ['kind: ClusterRoleBinding', 0], ['subjects:', 0], ['- kind: Group', 0], ['  name: system:authenticated', 1, 'Every authenticated user (including anyone with any valid identity) gets this role.'], ['roleRef:', 0], ['  kind: ClusterRole', 0], ['  name: helper', 0]] },
    { id: 'p3', title: 'A NetworkPolicy', lines: [
      ['apiVersion: networking.k8s.io/v1', 0], ['kind: NetworkPolicy', 0], ['metadata:', 0], ['  name: db-access', 0], ['  namespace: data', 0], ['spec:', 0], ['  podSelector:', 0], ['    matchLabels: {app: db}', 0], ['  policyTypes: ["Ingress", "Egress"]', 0], ['  ingress:', 0],
      ['  - from:', 0], ['    - ipBlock: {cidr: 0.0.0.0/0}', 1, 'Allows the whole internet (and every pod) to reach the database, which defeats the policy.'], ['    - namespaceSelector: {}', 1, 'An empty namespaceSelector matches every namespace: any pod anywhere in the cluster can connect.'], ['    ports:', 0], ['    - {port: 5432}', 0], ['  egress:', 0], ['  - {}', 1, 'An empty egress rule allows all outbound traffic: a compromised pod can exfiltrate freely.']] },
    { id: 'p4', title: 'A Deployment template', lines: [
      ['apiVersion: apps/v1', 0], ['kind: Deployment', 0], ['metadata: {name: agent}', 0], ['spec:', 0], ['  template:', 0], ['    spec:', 0], ['      hostNetwork: true', 1, 'The pod uses the node\'s network stack and can reach node-local services and ports.'], ['      automountServiceAccountToken: true', 1, 'The API token is mounted although this agent never calls the API; turn it off when unused.'],
      ['      containers:', 0], ['      - name: a', 0], ['        image: registry.example.com/agent@sha256:4f1c…', 0], ['        securityContext:', 0], ['          allowPrivilegeEscalation: true', 1, 'Lets a process gain more privileges than its parent (setuid binaries, for example).'], ['          readOnlyRootFilesystem: false', 1, 'A writable root filesystem lets an attacker drop tools and modify binaries.'],
      ['          capabilities: {drop: ["ALL"]}', 0], ['        volumeMounts:', 0], ['        - {name: sock, mountPath: /var/run/docker.sock}', 1, 'Access to the container runtime socket is root on the node.'], ['      volumes:', 0], ['      - {name: sock, hostPath: {path: /var/run/docker.sock}}', 1, 'The other half of the same problem: the runtime socket from the host.']] },
    { id: 'p5', title: 'API server flags', lines: [
      ['- kube-apiserver', 0], ['    - --advertise-address=10.0.0.10', 0], ['    - --anonymous-auth=true', 1, 'Unauthenticated requests are treated as system:anonymous; keep this off unless you know why you need it.'], ['    - --authorization-mode=AlwaysAllow', 1, 'Every authenticated request is allowed: RBAC is not consulted at all. Use Node,RBAC.'],
      ['    - --client-ca-file=/etc/kubernetes/pki/ca.crt', 0], ['    - --enable-admission-plugins=NodeRestriction', 0], ['    - --etcd-cafile=/etc/kubernetes/pki/etcd/ca.crt', 0], ['    - --profiling=true', 1, 'Exposes profiling endpoints that leak internals and cost CPU; the hardening guides turn it off.'],
      ['    - --tls-cert-file=/etc/kubernetes/pki/apiserver.crt', 0], ['    - --tls-private-key-file=/etc/kubernetes/pki/apiserver.key', 0], ['    - --audit-log-path=', 1, 'An empty audit path means no audit log: you cannot reconstruct who did what.']] },
    { id: 'p6', title: 'A namespace and its secret', lines: [
      ['apiVersion: v1', 0], ['kind: Namespace', 0], ['metadata:', 0], ['  name: payments', 0], ['  labels:', 0], ['    pod-security.kubernetes.io/enforce: privileged', 1, 'The privileged level allows anything: the namespace enforces nothing. Use baseline or restricted.'], ['---', 0], ['apiVersion: v1', 0], ['kind: Secret', 0], ['metadata: {name: stripe, namespace: payments}', 0], ['type: Opaque', 0],
      ['stringData:', 0], ['  api-key: sk_live_51Hxxxxxxxxxxxx', 1, 'A real-looking key committed in plain text. Keep secrets out of git: sealed/external secret tools, or create them at deploy time.'], ['---', 0], ['apiVersion: v1', 0], ['kind: ConfigMap', 0], ['metadata: {name: app, namespace: payments}', 0], ['data:', 0], ['  LOG_LEVEL: info', 0], ['  DB_URL: postgres://admin:S3cret@db:5432/pay', 1, 'A credential inside a ConfigMap: ConfigMaps are readable by anyone who can read config and are not protected like Secrets.']] }
  ];

  // ───────────────────────── trainer state ─────────────────────────
  var S = { inc: null, lad: null, sec: null };
  function norm(c) { c = String(c || '').trim().replace(/\s+/g, ' '); return c.replace(/^k /, 'kubectl ').replace(/^kubectl\s+--namespace[ =]\S+\s+/, 'kubectl '); }
  function rungOk(r, cmd) { var c = norm(cmd); return r.need.every(function (re) { try { return new RegExp(re, 'i').test(c); } catch (e) { return false; } }); }
  KL.ladderCheck = rungOk;

  // ── incident replays ──
  function incHtml() {
    var d = load(), done = d.incDone || {};
    if (!S.inc) {
      return '<div class="tr-card"><h3>Incident replays</h3><p class="pro-note">Read the evidence the way you would at 2 a.m., then choose the next move. Each replay is 2 to 3 steps, with the reason after every choice. Scenarios are written for this app; they are practice, not a prediction of any exam.</p><div class="tr-inclist">' +
        KL.incidents.map(function (x) { return '<button class="tr-inc" data-inc="' + x.id + '"><b>' + esc(x.title) + '</b><small>' + x.steps.length + ' steps' + (done[x.id] ? ' · done' : '') + '</small></button>'; }).join('') + '</div></div>';
    }
    var inc = KL.incidents.filter(function (x) { return x.id === S.inc.id; })[0], st = inc.steps[S.inc.i];
    if (!st) { var pct = Math.round(S.inc.ok / inc.steps.length * 100); return '<div class="tr-card"><h3>' + esc(inc.title) + ': ' + S.inc.ok + ' of ' + inc.steps.length + ' right</h3><p>' + (pct === 100 ? 'Clean replay.' : 'Worth one more pass: the wrong turns here are the usual ones.') + '</p><p><button class="btn-primary" id="incAgain">Another replay</button></p></div>'; }
    var a = S.inc.picked;
    return '<div class="tr-card tr-incbox"><div class="tr-meta">' + esc(inc.title) + ' · step ' + (S.inc.i + 1) + ' of ' + inc.steps.length + '</div>' + (S.inc.i === 0 ? '<p>' + esc(inc.intro).replace(/`([^`]+)`/g, '<code>$1</code>') + '</p>' : '') +
      '<pre class="tr-err tr-ev">' + esc(st.ev) + '</pre><h3 class="tr-q">' + esc(st.q) + '</h3><div class="tr-opts">' + st.opts.map(function (o, k) { var cls = a === null ? '' : (k === st.ans ? ' good' : (k === a ? ' bad' : ' dim')); return '<button class="tr-opt' + cls + '" data-k="' + k + '"' + (a !== null ? ' disabled' : '') + '>' + esc(o) + '</button>'; }).join('') + '</div>' +
      (a !== null ? '<p class="tr-exp" role="status"><b>' + (a === st.ans ? 'Right.' : 'Not quite.') + '</b> ' + esc(st.exp) + '</p><p><button class="btn-primary" id="incNext">' + (S.inc.i + 1 < inc.steps.length ? 'Next step' : 'Finish') + '</button></p>' : '') + '</div>';
  }
  function incBind() {
    document.querySelectorAll('.tr-inc').forEach(function (b) { b.onclick = function () { S.inc = { id: b.dataset.inc, i: 0, ok: 0, picked: null }; redraw(); }; });
    document.querySelectorAll('.tr-incbox .tr-opt').forEach(function (b) { b.onclick = function () {
      var inc = KL.incidents.filter(function (x) { return x.id === S.inc.id; })[0], st = inc.steps[S.inc.i]; S.inc.picked = +b.dataset.k; if (S.inc.picked === st.ans) S.inc.ok++;
      if (S.inc.i + 1 >= inc.steps.length) { var d = load(); d.incDone = d.incDone || {}; d.incDone[inc.id] = 1; save(d); } touch(); redraw(); var nx = $('incNext'); if (nx) nx.focus(); }; });
    var nx = $('incNext'); if (nx) nx.onclick = function () { S.inc.i++; S.inc.picked = null; redraw(); };
    var ag = $('incAgain'); if (ag) ag.onclick = function () { S.inc = null; redraw(); };
  }

  // ── command ladders ──
  function ladHtml() {
    var d = load(), done = d.ladDone || {};
    if (!S.lad) {
      return '<div class="tr-card"><h3>Command ladders</h3><p class="pro-note">Each ladder starts with a simple command and the goal grows one rung at a time. Type the command; short forms such as <code>k</code> for <code>kubectl</code> and <code>-n</code> for <code>--namespace</code> are accepted. Checking is on the command text, so flag order does not matter.</p><div class="tr-inclist">' +
        KL.ladders.map(function (x) { return '<button class="tr-inc" data-lad="' + x.id + '"><b>' + esc(x.title) + '</b><small>' + x.rungs.length + ' rungs' + (done[x.id] ? ' · climbed' : '') + '</small></button>'; }).join('') + '</div></div>';
    }
    var lad = KL.ladders.filter(function (x) { return x.id === S.lad.id; })[0], r = lad.rungs[S.lad.i];
    if (!r) return '<div class="tr-card"><h3>' + esc(lad.title) + ': climbed</h3><p>All ' + lad.rungs.length + ' rungs' + (S.lad.hints ? ' (' + S.lad.hints + ' shown answers)' : ' without a shown answer') + '.</p><p><button class="btn-primary" id="ladAgain">Another ladder</button></p></div>';
    return '<div class="tr-card tr-ladbox"><div class="tr-meta">' + esc(lad.title) + ' · rung ' + (S.lad.i + 1) + ' of ' + lad.rungs.length + '</div><div class="tr-rungs" aria-hidden="true">' + lad.rungs.map(function (_, k) { return '<i class="' + (k < S.lad.i ? 'on' : k === S.lad.i ? 'cur' : '') + '"></i>'; }).join('') + '</div>' +
      '<h3 class="tr-q">' + esc(r.g).replace(/`([^`]+)`/g, '<code>$1</code>') + '</h3><form id="ladForm" autocomplete="off"><label class="sr-only" for="ladIn">Your command</label><input id="ladIn" class="tr-input" spellcheck="false" autocapitalize="off" autocorrect="off" placeholder="kubectl …" value="' + esc(S.lad.draft || '') + '"> <button class="btn-primary" type="submit">Check</button> <button class="btn-quiet" type="button" id="ladShow">Show an answer</button></form>' +
      '<p id="ladMsg" class="tr-exp" role="status">' + (S.lad.msg || '') + '</p></div>';
  }
  function ladBind() {
    document.querySelectorAll('[data-lad]').forEach(function (b) { b.onclick = function () { S.lad = { id: b.dataset.lad, i: 0, hints: 0, msg: '' }; redraw(); var i = $('ladIn'); if (i) i.focus(); }; });
    var f = $('ladForm'); if (f) {
      var lad = KL.ladders.filter(function (x) { return x.id === S.lad.id; })[0], r = lad.rungs[S.lad.i];
      f.onsubmit = function (e) { e.preventDefault(); var v = $('ladIn').value;
        if (rungOk(r, v)) { S.lad.i++; S.lad.msg = '<b>Right.</b> ' + esc(r.tip); S.lad.draft = ''; if (S.lad.i >= lad.rungs.length) { var d = load(); d.ladDone = d.ladDone || {}; d.ladDone[lad.id] = 1; save(d); } touch(); redraw(); var i2 = $('ladIn'); if (i2) i2.focus(); }
        else { S.lad.draft = v; $('ladMsg').innerHTML = '<b>Not yet.</b> It must reach the goal exactly as written; check the resource, the namespace and the flags.'; $('ladIn').focus(); } };
      $('ladShow').onclick = function () { S.lad.hints++; S.lad.draft = ''; $('ladMsg').innerHTML = 'One accepted answer: <code>' + esc(r.ex) + '</code>'; $('ladIn').value = r.ex; $('ladIn').focus(); };
    }
    var ag = $('ladAgain'); if (ag) ag.onclick = function () { S.lad = null; redraw(); };
  }

  // ── security reading drills ──
  function secHtml() {
    var d = load(), done = d.secDone || {};
    if (!S.sec) {
      return '<div class="tr-card"><h3>Security reading drills</h3><p class="pro-note">Read a manifest the way a reviewer does: tap every line that is a risk, then check. You are scored on what you found and on what you flagged wrongly. The snippets are invented examples of common mistakes.</p><div class="tr-inclist">' +
        KL.secDrills.map(function (x) { return '<button class="tr-inc" data-sec="' + x.id + '"><b>' + esc(x.title) + '</b><small>' + x.lines.filter(function (l) { return l[1]; }).length + ' risks hidden' + (done[x.id] ? ' · done' : '') + '</small></button>'; }).join('') + '</div></div>';
    }
    var s = KL.secDrills.filter(function (x) { return x.id === S.sec.id; })[0], chk = S.sec.checked;
    var risky = s.lines.filter(function (l) { return l[1]; }).length, hit = 0, falsePos = 0;
    var rows = s.lines.map(function (l, k) {
      var on = S.sec.sel[k], cls = 'tr-sl' + (on ? ' on' : '');
      if (chk) { if (l[1] && on) { cls += ' good'; hit++; } else if (l[1]) cls += ' miss'; else if (on) { cls += ' bad'; falsePos++; } }
      return '<li><button type="button" class="' + cls + '" data-ln="' + k + '" aria-pressed="' + (on ? 'true' : 'false') + '"' + (chk ? ' disabled' : '') + '><code>' + esc(l[0]) + '</code></button>' + (chk && l[1] ? '<p class="tr-why"><b>' + (on ? 'Found: ' : 'Missed: ') + '</b>' + esc(l[2]) + '</p>' : '') + (chk && !l[1] && on ? '<p class="tr-why"><b>Fine line.</b> Nothing risky here on its own.</p>' : '') + '</li>';
    }).join('');
    return '<div class="tr-card tr-secbox"><div class="tr-meta">' + esc(s.title) + ' · ' + risky + ' risky lines</div><ol class="tr-lines">' + rows + '</ol>' +
      (chk ? '<p class="tr-exp" role="status"><b>' + hit + ' of ' + risky + ' risks found, ' + falsePos + ' wrong flag' + (falsePos === 1 ? '' : 's') + '.</b></p><p><button class="btn-primary" id="secAgain">Another snippet</button></p>' : '<p><button class="btn-primary" id="secCheck">Check my flags</button> <button class="btn-quiet" id="secBack">Back</button></p>') + '</div>';
  }
  function secBind() {
    document.querySelectorAll('[data-sec]').forEach(function (b) { b.onclick = function () { S.sec = { id: b.dataset.sec, sel: {}, checked: false }; redraw(); }; });
    document.querySelectorAll('.tr-sl').forEach(function (b) { b.onclick = function () { var k = b.dataset.ln; S.sec.sel[k] = !S.sec.sel[k]; b.classList.toggle('on', !!S.sec.sel[k]); b.setAttribute('aria-pressed', S.sec.sel[k] ? 'true' : 'false'); }; });
    var c = $('secCheck'); if (c) c.onclick = function () { S.sec.checked = true; var d = load(); d.secDone = d.secDone || {}; d.secDone[S.sec.id] = 1; save(d); touch(); redraw(); };
    var a = $('secAgain'); if (a) a.onclick = function () { S.sec = null; redraw(); };
    var b = $('secBack'); if (b) b.onclick = function () { S.sec = null; redraw(); };
  }

  KL.trainersMore = {
    tabs: [['inc', 'Incident replays'], ['lad', 'Command ladders'], ['sec', 'Security reading']],
    html: function (t) { return t === 'inc' ? incHtml() : t === 'lad' ? ladHtml() : secHtml(); },
    bind: function (t) { if (t === 'inc') incBind(); else if (t === 'lad') ladBind(); else secBind(); }
  };
})();
