/* Glossary page (#glossary): searchable terms with a "practise it" link, and "Why" cards (a question on the front, the reason on the back, flip to check).
   Definitions are short and original. Everything is local; "got it" marks are kept on this device. */
(function () {
  'use strict';
  var KL = window.KL = window.KL || {};
  function esc(s) { return String(s).replace(/[&<>"]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]; }); }
  function $(i) { return document.getElementById(i); }
  var KEY = 'kubedrill:why';
  function load() { try { return JSON.parse(localStorage.getItem(KEY)) || {}; } catch (e) { return {}; } }
  function save(d) { try { localStorage.setItem(KEY, JSON.stringify(d)); } catch (e) { /* ignore */ } }

  // category per term; [definition, category, lab id to practise or '']
  var CAT = { core: 'Core', work: 'Workloads', net: 'Networking', store: 'Storage', sec: 'Security', ops: 'Operations' };
  var BASE = { 'control plane': 'core', 'API server': 'core', etcd: 'core', scheduler: 'core', kubelet: 'core', 'kube-proxy': 'net', controller: 'core', reconcile: 'core', pod: 'work', ReplicaSet: 'work', Deployment: 'work', StatefulSet: 'work', DaemonSet: 'work', maxSurge: 'work', maxUnavailable: 'work', 'readiness probe': 'work', 'liveness probe': 'work', Service: 'net', endpoints: 'net', ClusterIP: 'net', NetworkPolicy: 'net', CoreDNS: 'net', PersistentVolume: 'store', PersistentVolumeClaim: 'store', StorageClass: 'store', ConfigMap: 'work', Secret: 'sec', requests: 'work', limits: 'work', 'QoS class': 'work', taint: 'work', toleration: 'work', affinity: 'work', RBAC: 'sec', Role: 'sec', ClusterRole: 'sec', ServiceAccount: 'sec', namespace: 'core', CRD: 'ops', operator: 'ops', 'Helm chart': 'ops', Kustomize: 'ops', GitOps: 'ops', 'admission controller': 'sec' };
  var LAB = { etcd: 's236-selective-restore', scheduler: 's07-scheduling', 'readiness probe': 's237-observability-evidence', 'liveness probe': 's237-observability-evidence', NetworkPolicy: 's12-netpol-isolate', RBAC: 's11-rbac-sa', ServiceAccount: 's22-sa-token', taint: 's238-two-workers-four-rules', toleration: 's238-two-workers-four-rules', affinity: 's238-two-workers-four-rules', StorageClass: 's160-pvc-expand', PersistentVolumeClaim: 's160-pvc-expand', Deployment: 's06-rollout-rollback', requests: 's119-quota-limitrange', limits: 's119-quota-limitrange', endpoints: 's04-no-endpoints', Service: 's04-no-endpoints', ConfigMap: 's05-config-error', Secret: 's05-config-error' };
  var MORE = {
    'Ingress': ['An API object that routes outside HTTP(S) traffic to Services by host and path. It needs an ingress controller to do anything.', 'net'],
    'Gateway API': ['The newer family of routing objects (Gateway, HTTPRoute) that separates who runs the proxy from who owns the routes.', 'net'],
    'NodePort': ['A Service type that opens the same port on every node and forwards it to the Service.', 'net'],
    'LoadBalancer': ['A Service type that asks the cloud for an external load balancer in front of the Service.', 'net'],
    'headless Service': ['A Service with `clusterIP: None`: DNS returns the pod IPs directly. StatefulSets use one for stable names.', 'net'],
    'DNS search path': ['The list of suffixes (`ns.svc.cluster.local`, …) a pod tries when you use a short name; ndots decides how many dots count as a full name.', 'net'],
    'CNI': ['The plugin interface that gives pods their network. Without a working CNI, nodes stay NotReady.', 'net'],
    'kube-dns': ['The older name of the cluster DNS Service; today CoreDNS answers behind it.', 'net'],
    'Job': ['A controller that runs pods to completion, retrying until a set number succeed.', 'work'],
    'CronJob': ['Creates Jobs on a schedule. `concurrencyPolicy` decides what happens when runs overlap.', 'work'],
    'init container': ['A container that must finish before the app containers start; used for waiting on a dependency or preparing files.', 'work'],
    'sidecar': ['A helper container that runs next to the app in the same pod and shares its network and volumes (log shipper, proxy).', 'work'],
    'label': ['A key=value tag on an object. Selectors use labels to find things; they are how Services and Deployments pick pods.', 'core'],
    'selector': ['A query over labels. If a Service selector matches no Ready pod, the Service has no endpoints.', 'core'],
    'annotation': ['Metadata for tools and humans. Unlike labels, annotations are not used to select objects.', 'core'],
    'finalizer': ['A marker that stops an object from being removed until a controller finishes its cleanup. A stuck Terminating object often has one.', 'core'],
    'ownerReference': ['A link from a child to its owner (pod to ReplicaSet). Deleting the owner deletes its children.', 'core'],
    'resourceVersion': ['A counter the API server bumps on every change; clients use it for watches and to detect conflicting edits.', 'core'],
    'watch': ['A long-lived request that streams changes to objects. Controllers and kubelets use it instead of polling.', 'core'],
    'static pod': ['A pod run directly by a kubelet from a manifest file on the node (the control plane on kubeadm clusters).', 'ops'],
    'kubeadm': ['The tool that bootstraps and upgrades a cluster by writing manifests and certificates for the control plane.', 'ops'],
    'kubeconfig': ['The file that holds clusters, users and contexts that kubectl uses. `KUBECONFIG` can point to several.', 'ops'],
    'context': ['A named (cluster, user, namespace) triple in a kubeconfig. The wrong current context is a classic outage cause.', 'ops'],
    'drain': ['Evict the pods from a node (and cordon it) before maintenance. A PodDisruptionBudget can block it.', 'ops'],
    'cordon': ['Mark a node unschedulable so no new pods land on it; running pods stay.', 'ops'],
    'PodDisruptionBudget': ['A limit on how many pods of an app may be voluntarily down at once; it protects availability during drains.', 'ops'],
    'HorizontalPodAutoscaler': ['Changes the replica count of a workload from a metric such as CPU. It needs requests and a metrics source.', 'ops'],
    'VerticalPodAutoscaler': ['Recommends or applies better requests and limits for a workload over time.', 'ops'],
    'metrics-server': ['The small add-on that provides live CPU and memory numbers for `kubectl top` and for the HPA.', 'ops'],
    'priorityClass': ['A named priority for pods. Under pressure, the scheduler can evict lower-priority pods to place higher ones.', 'work'],
    'preemption': ['The scheduler evicting lower-priority pods to make room for a pending higher-priority pod.', 'work'],
    'topology spread': ['A rule that spreads replicas across zones or nodes so one failure does not take them all.', 'work'],
    'nodeSelector': ['The simplest rule to place a pod on nodes with given labels.', 'work'],
    'anti-affinity': ['A rule that keeps pods apart, for example never two replicas on one node.', 'work'],
    'rolling update': ['Replacing pods gradually, new before old, within maxSurge and maxUnavailable.', 'work'],
    'rollout': ['The process of moving a workload to a new template. `kubectl rollout` shows status, history and undo.', 'work'],
    'CrashLoopBackOff': ['A container keeps crashing and the kubelet waits longer between restarts. Read the previous logs and the exit code.', 'work'],
    'ImagePullBackOff': ['The kubelet cannot pull the image (wrong name or tag, private registry, no credentials) and is backing off.', 'work'],
    'OOMKilled': ['The container used more memory than its limit and the kernel killed it (exit code 137).', 'work'],
    'Pending': ['The pod exists but is not running yet: usually unscheduled (resources, taints, affinity) or waiting for a volume.', 'work'],
    'emptyDir': ['A scratch volume that lives and dies with the pod.', 'store'],
    'hostPath': ['A volume that mounts a path from the node. Convenient, and risky outside of system pods.', 'store'],
    'volumeClaimTemplate': ['The part of a StatefulSet that makes one PersistentVolumeClaim per replica.', 'store'],
    'reclaim policy': ['What happens to a PersistentVolume when its claim is deleted: Delete the storage, or Retain it.', 'store'],
    'access mode': ['How a volume may be mounted: ReadWriteOnce, ReadOnlyMany, ReadWriteMany (and ReadWriteOncePod).', 'store'],
    'CSI': ['The plugin interface that lets storage vendors provide volumes to Kubernetes.', 'store'],
    'snapshot': ['A point-in-time copy of a volume that can be restored into a new claim.', 'store'],
    'etcdctl snapshot': ['The command that saves etcd to a file. A cluster backup is mostly this file plus its certificates.', 'ops'],
    'certificate': ['The signed identity for a component or user. Expired control-plane certificates are a common cause of a dead cluster.', 'sec'],
    'CSR': ['A CertificateSigningRequest object: ask the cluster CA to sign a key. Approve only what you have decoded.', 'sec'],
    'Pod Security Standards': ['Three built-in levels (privileged, baseline, restricted) that limit what pods may do; enforced per namespace by labels.', 'sec'],
    'securityContext': ['Pod and container settings for user, groups, capabilities, privilege and filesystem access.', 'sec'],
    'capability': ['A slice of root power (for example NET_ADMIN). Drop ALL and add back only what is needed.', 'sec'],
    'seccomp': ['A kernel filter that limits which system calls a container may make.', 'sec'],
    'AppArmor': ['A Linux security module that restricts what a program can access, set per container.', 'sec'],
    'ValidatingAdmissionPolicy': ['A built-in, no-webhook rule (written in CEL) that the API server checks before it stores an object.', 'sec'],
    'audit log': ['A record of API requests: who did what, when. Without one you cannot reconstruct an incident.', 'sec'],
    'least privilege': ['Give each identity only the access it needs, nothing wider.', 'sec'],
    'image digest': ['The immutable `sha256:…` identity of an image. A tag can move; a digest cannot.', 'sec'],
    'supply chain': ['Everything between source code and a running container: dependencies, builds, registries and deployments.', 'sec'],
    'runtime class': ['Selects an alternative container runtime (such as a sandboxed one) for a pod.', 'sec'],
    'webhook': ['An HTTP callback the API server calls to validate or change objects during admission.', 'sec'],
    'impersonation': ['Acting as another user or group (`--as`) to test or use their permissions, if RBAC allows it.', 'sec'],
    'node': ['A worker machine (virtual or physical) that runs pods under a kubelet.', 'core'],
    'container runtime': ['The software that actually runs containers on a node (containerd, CRI-O).', 'core'],
    'CRI': ['The interface between the kubelet and a container runtime.', 'core'],
    'API group': ['A way the API is organised: `apps`, `batch`, `networking.k8s.io`. The core group has an empty name.', 'core'],
    'subresource': ['A part of an object with its own endpoint and permissions, such as `pods/log` or `deployments/scale`.', 'core'],
    'server-side apply': ['Apply where the server tracks which manager owns each field, so teams can share an object without clobbering each other.', 'ops'],
    'dry run': ['Ask the API server what would happen without saving: `--dry-run=server` also runs admission.', 'ops'],
    'jsonpath': ['A small query language for pulling fields out of `-o json` output.', 'ops'],
    'kubectl explain': ['Prints the documented fields of any resource from the cluster itself: the fastest offline reference.', 'ops']
  };
  // "why" cards: [question, answer, lab id or '']
  var WHY = [
    ['Why does deleting a Deployment\'s pod just make a new one?', 'The Deployment owns a ReplicaSet and the ReplicaSet owns the pods. The controller compares desired replicas with actual and creates a replacement. Delete the Deployment to stop it.', 's06-rollout-rollback'],
    ['Why can a pod be Running but not Ready?', 'Running means the container process started. Ready means the readiness probe passes. A Service only sends traffic to Ready pods, so a failing probe removes the pod from the endpoints.', 's237-observability-evidence'],
    ['Why does a Service with correct pods still have no endpoints?', 'Endpoints are built from pods whose labels match the Service selector and that are Ready. A one-letter label typo or a failing probe leaves the list empty.', 's04-no-endpoints'],
    ['Why is a pod Pending forever with no events from the kubelet?', 'The kubelet never saw it: no node was chosen. The scheduler\'s reason is on the pod (describe): resources, taints, affinity or an unbound volume.', 's07-scheduling'],
    ['Why does the scheduler care about requests, not real usage?', 'Placement has to be decided before the pod runs, so the scheduler adds up requests against node capacity. Real usage only matters later, for limits and eviction.', 's119-quota-limitrange'],
    ['Why does a container get OOMKilled even when the node has free memory?', 'The memory limit is enforced per container by the kernel. Hitting the container\'s own limit kills it regardless of what the node has free.', 's03-oomkilled'],
    ['Why does CPU limit make an app slow but not crash it?', 'CPU is compressible: past the limit the container is throttled, not killed. Memory is not compressible, so past its limit the container dies.', 's119-quota-limitrange'],
    ['Why are Secrets "encoded" but not safe by default?', 'The values are base64, which is only formatting. Anyone with read access to the Secret (or etcd) can decode it. Use RBAC, encryption at rest and keep them out of git.', 's05-config-error'],
    ['Why do environment variables from a ConfigMap not update in a running pod?', 'Env vars are read when the container starts. Mounted ConfigMap files do update (after a short delay), but a process has to re-read them. Restart or roll out to pick up env changes.', 's05-config-error'],
    ['Why does `kubectl rollout undo` create a new revision?', 'Revisions only move forward. Undo copies an older template into a new revision so the history stays an honest log.', 's06-rollout-rollback'],
    ['Why can\'t I edit a Job\'s pod template?', 'A Job\'s template is immutable once created because its pods are already running or finished from it. Delete and recreate the Job with the change.', 's171-capstone-ckad'],
    ['Why does a drain hang on a pod?', 'A PodDisruptionBudget would be violated, or the pod has local storage or no controller. Relax the budget by the smallest amount, or fix the pod, rather than deleting protection.', 's234-upgrade-through-pdb'],
    ['Why does a NetworkPolicy make connections hang instead of fail?', 'Dropped packets get no reply, so the client waits until it times out. A closed port answers "refused" quickly; silence is the signature of a policy or firewall.', 's12-netpol-isolate'],
    ['Why does a policy with an empty podSelector affect every pod?', 'An empty selector matches all pods in the namespace. That is useful for default-deny, and surprising if you meant one app.', 's12-netpol-isolate'],
    ['Why do pods find each other by name?', 'CoreDNS answers `service.namespace.svc.cluster.local` from Service objects, and each pod\'s resolv.conf has search suffixes that complete short names.', ''],
    ['Why does a short name work in the same namespace but not across namespaces?', 'The pod\'s search path starts with its own namespace. For another namespace use `service.namespace` or the full name.', ''],
    ['Why does a StatefulSet pod keep its name and volume?', 'Each replica has a stable ordinal identity, a stable DNS name through the headless Service, and its own claim from the volumeClaimTemplate that survives rescheduling.', 's160-pvc-expand'],
    ['Why is a PVC stuck Pending?', 'No matching volume or class can satisfy it: a wrong storageClassName, no provisioner, or a binding mode that waits for the first pod.', 's160-pvc-expand'],
    ['Why can\'t you shrink a volume?', 'Expansion is supported by most drivers, shrinking is not: it risks destroying data. Plan sizes up, and restore from a snapshot to a smaller claim if needed.', 's160-pvc-expand'],
    ['Why does deleting a namespace sometimes hang in Terminating?', 'Something inside has a finalizer or an API it cannot reach, so cleanup never completes. Find what remains with `kubectl api-resources` and get -n.', ''],
    ['Why do RBAC mistakes look like "forbidden" rather than "not found"?', 'Authorization runs before lookup: if you cannot get the thing you are told you may not, never whether it exists. Use `kubectl auth can-i --as`.', 's11-rbac-sa'],
    ['Why is a RoleBinding to a ClusterRole still limited to one namespace?', 'The binding decides the scope. A ClusterRole bound with a RoleBinding grants its rules only inside that binding\'s namespace.', 's11-rbac-sa'],
    ['Why shouldn\'t the default ServiceAccount get permissions?', 'Every pod without its own account uses it, so any pod in the namespace would inherit the access. Create a dedicated account per workload.', 's22-sa-token'],
    ['Why is `privileged: true` such a big deal?', 'The container gets nearly all host capabilities and device access. A bug in it becomes a bug on the node.', ''],
    ['Why pin images by digest?', 'A tag can be re-pushed to point at different content. A digest names exact content, so what you tested is what runs.', ''],
    ['Why does the API server need etcd, and what if it is lost?', 'etcd stores every object. Running pods keep running without it, but nothing can change. Without a backup the desired state is gone.', 's236-selective-restore'],
    ['Why upgrade the control plane before the nodes?', 'Kubelets may be older than the API server (within the skew policy) but never newer. The control plane goes first, then the nodes one at a time.', 's234-upgrade-through-pdb'],
    ['Why upgrade only one minor version at a time?', 'Components are tested against neighbouring versions only. Skipping a version breaks the skew rules and removed APIs can strand your manifests.', 's79-kubeadm-upgrade'],
    ['Why does the HPA show `<unknown>` for CPU?', 'It has no metrics: metrics-server is missing, or the pods have no CPU requests so a percentage cannot be computed.', ''],
    ['Why does `kubectl apply` warn about a missing annotation?', 'Apply compares your file with the last-applied record. An object made with `create` has none, so the first apply patches it and writes the annotation.', ''],
    ['Why use `--dry-run=client -o yaml`?', 'It prints a correct manifest without creating anything, so you generate the boring parts and edit only what is special. It is the fastest habit for an exam or a late-night fix.', ''],
    ['Why check `kubectl config current-context` before a change?', 'The same command in the wrong cluster is an outage. Contexts decide where a command lands; a quick look costs a second.', 's239-add-context-then-work'],
    ['Why do static pods ignore `kubectl delete`?', 'The kubelet owns them from a manifest file; the API object is only a mirror. Change or remove the file on the node.', 's173-scheduler-down']
  ];
  KL.glossaryAll = null;
  function all() {
    if (KL.glossaryAll) return KL.glossaryAll;
    var out = [], seen = {}, g = KL.glossary || {};
    Object.keys(g).forEach(function (k) { out.push({ t: k, d: g[k], c: BASE[k] || 'core', lab: LAB[k] || '' }); seen[k.toLowerCase()] = 1; });
    Object.keys(MORE).forEach(function (k) { if (seen[k.toLowerCase()]) return; out.push({ t: k, d: MORE[k][0], c: MORE[k][1], lab: LAB[k] || '' }); });
    out.sort(function (a, b) { return a.t.toLowerCase() < b.t.toLowerCase() ? -1 : 1; });
    return (KL.glossaryAll = out);
  }
  KL.whyCards = WHY.map(function (w, i) { return { id: 'w' + (i + 1), q: w[0], a: w[1], lab: w[2] }; });
  KL.glossaryCats = CAT;

  var S = { tab: 'terms', q: '', cat: 'all', i: 0, flip: false, order: null };
  function inline(s) { return esc(s).replace(/`([^`]+)`/g, '<code>$1</code>'); }
  function labLink(id, text) { var l = KL.Labs && KL.Labs.byId && KL.Labs.byId[id]; return l ? '<a href="#lab/' + esc(id) + '">' + esc(text || ('Practise: ' + l.num + ' ' + l.title)) + '</a>' : ''; }
  function termsHtml() {
    var q = S.q.trim().toLowerCase(), list = all().filter(function (x) { return (S.cat === 'all' || x.c === S.cat) && (!q || x.t.toLowerCase().indexOf(q) >= 0 || x.d.toLowerCase().indexOf(q) >= 0); });
    return '<div class="gl-bar"><label class="sr-only" for="glQ">Search terms</label><input id="glQ" type="search" class="tr-input" placeholder="Search ' + all().length + ' terms" value="' + esc(S.q) + '" autocomplete="off"><div class="gl-cats" role="group" aria-label="Category">' +
      '<button class="gl-cat' + (S.cat === 'all' ? ' on' : '') + '" data-c="all" aria-pressed="' + (S.cat === 'all') + '">All</button>' + Object.keys(CAT).map(function (c) { return '<button class="gl-cat' + (S.cat === c ? ' on' : '') + '" data-c="' + c + '" aria-pressed="' + (S.cat === c) + '">' + CAT[c] + '</button>'; }).join('') + '</div></div>' +
      '<p class="pro-note" id="glCount" role="status">' + list.length + ' term' + (list.length === 1 ? '' : 's') + '</p>' +
      (list.length ? '<dl class="gl-list">' + list.map(function (x) { return '<div class="gl-item"><dt>' + esc(x.t) + ' <small>' + CAT[x.c] + '</small></dt><dd>' + inline(x.d) + (x.lab ? ' ' + labLink(x.lab) : '') + '</dd></div>'; }).join('') + '</dl>' : '<p class="gl-empty">No term matches "' + esc(S.q) + '". Try a shorter word, or open the <a href="#decode">error decoder</a> if you have an error message.</p>');
  }
  function order() { if (!S.order) { var d = load(), known = d.known || {}; S.order = KL.whyCards.map(function (c) { return c.id; }).sort(function (a, b) { return (known[a] ? 1 : 0) - (known[b] ? 1 : 0) || (Math.random() - .5); }); } return S.order; }
  function whyHtml() {
    var ord = order(), d = load(), known = d.known || {}, id = ord[S.i], card = KL.whyCards.filter(function (c) { return c.id === id; })[0], nKnown = Object.keys(known).length;
    if (!card) { S.i = 0; return whyHtml(); }
    return '<p class="pro-note">Flip each card after you have answered it in your head. Cards you mark as known move to the back. ' + nKnown + ' of ' + KL.whyCards.length + ' known.</p>' +
      '<div class="gl-deck"><button type="button" class="gl-card' + (S.flip ? ' flipped' : '') + '" id="glCard" aria-label="' + (S.flip ? 'Answer shown. Press to see the question.' : 'Question. Press to show the answer.') + '"><span class="gl-face gl-front"><small>Why ' + (S.i + 1) + ' of ' + ord.length + '</small>' + inline(card.q) + '<em>Tap to flip</em></span><span class="gl-face gl-back" aria-hidden="' + (S.flip ? 'false' : 'true') + '"><small>The reason</small>' + inline(card.a) + '</span></button>' +
      '<div class="gl-actions"><button class="btn-quiet" id="glPrev"' + (S.i === 0 ? ' disabled' : '') + '>Back</button><button class="btn-secondary" id="glAgain">Show again later</button><button class="btn-primary" id="glKnown">I knew it</button></div>' + (card.lab ? '<p class="gl-lab" id="glLab"' + (S.flip ? '' : ' hidden') + '>' + labLink(card.lab) + '</p>' : '') + '</div>';
  }
  function draw() {
    var root = $('glRoot'); if (!root) return;
    root.innerHTML = '<div class="section-header"><div class="section-tag">Reference</div><h2 class="section-title">Glossary and why cards</h2><p class="section-desc">Plain-language definitions, and the reasons behind the behaviours that trip people up. Works offline.</p></div>' +
      '<div class="an-tabs" role="tablist"><button class="an-tab' + (S.tab === 'terms' ? ' active' : '') + '" role="tab" aria-selected="' + (S.tab === 'terms') + '" data-t="terms">Terms</button><button class="an-tab' + (S.tab === 'why' ? ' active' : '') + '" role="tab" aria-selected="' + (S.tab === 'why') + '" data-t="why">Why cards</button></div>' +
      '<div class="tr-card gl-body">' + (S.tab === 'terms' ? termsHtml() : whyHtml()) + '</div>';
    root.querySelectorAll('.an-tabs .an-tab').forEach(function (b) { b.onclick = function () { S.tab = b.dataset.t; S.flip = false; draw(); }; });
    if (S.tab === 'terms') {
      bindTerms();
    } else bindWhy();
  }
  function refreshTerms(focus) {
    var body = document.querySelector('.gl-body'); if (!body) return; var pos = focus && $('glQ') ? $('glQ').selectionStart : 0;
    body.innerHTML = termsHtml(); bindTerms();
    if (focus) { var q = $('glQ'); q.focus(); try { q.setSelectionRange(pos, pos); } catch (e) { /* ignore */ } }
  }
  function bindTerms() {
    document.querySelectorAll('.gl-cat').forEach(function (b) { b.onclick = function () { S.cat = b.dataset.c; refreshTerms(false); var on = document.querySelector('.gl-cat.on'); if (on) on.focus(); }; });
    var q = $('glQ'); if (q) q.oninput = function () { S.q = q.value; refreshTerms(true); };
  }
  function bindWhy() {
    var card = $('glCard'); if (card) card.onclick = function () {
      S.flip = !S.flip; card.classList.toggle('flipped', S.flip); card.setAttribute('aria-label', S.flip ? 'Answer shown. Press to see the question.' : 'Question. Press to show the answer.');
      var bk = card.querySelector('.gl-back'); if (bk) bk.setAttribute('aria-hidden', S.flip ? 'false' : 'true'); var lk = $('glLab'); if (lk) lk.hidden = !S.flip; };
    var go = function (d) { S.i = Math.max(0, Math.min(order().length - 1, S.i + d)); S.flip = false; draw(); var c = $('glCard'); if (c) c.focus(); };
    var k = $('glKnown'); if (k) k.onclick = function () { var dd = load(); dd.known = dd.known || {}; var ord = order(), id = ord[S.i]; dd.known[id] = 1; save(dd); ord.splice(S.i, 1); ord.push(id); if (S.i >= ord.length) S.i = 0; S.flip = false; try { KL.store.touchDay(); } catch (e) { /* ignore */ } draw(); var c = $('glCard'); if (c) c.focus(); };
    var a = $('glAgain'); if (a) a.onclick = function () { var dd = load(); if (dd.known) { delete dd.known[order()[S.i]]; save(dd); } var ord = order(), id = ord.splice(S.i, 1)[0]; ord.push(id); if (S.i >= ord.length) S.i = 0; S.flip = false; draw(); var c = $('glCard'); if (c) c.focus(); };
    var p = $('glPrev'); if (p) p.onclick = function () { go(-1); };
  }
  KL.route('glossary', function () { S.order = null; S.i = 0; S.flip = false; draw(); });
  KL.glossaryPage = { all: all, draw: draw };
})();
