/* Exam-craft data: a small offline INDEX of official kubernetes.io pages for the docs hunt, and broken-manifest drills for the YAML tab.
   All original. The index is a hand-picked subset (not a live copy of the docs); the real exam allows only the sites its handbook lists. */
(function (root) {
  'use strict';
  var KL = root.KL = root.KL || {}, K = 'https://kubernetes.io/docs/';
  var INDEX = [
    ['Pods', 'concepts/workloads/pods/', 'pod lifecycle phase restart policy termination'],
    ['Init containers', 'concepts/workloads/pods/init-containers/', 'init container run before app start order wait'],
    ['Liveness, readiness and startup probes', 'tasks/configure-pod-container/configure-liveness-readiness-startup-probes/', 'probe liveness readiness startup httpGet exec tcpSocket initialDelaySeconds'],
    ['Deployments', 'concepts/workloads/controllers/deployment/', 'deployment rollout rollback strategy revision maxSurge maxUnavailable'],
    ['StatefulSets', 'concepts/workloads/controllers/statefulset/', 'statefulset stable identity volumeClaimTemplates ordered headless'],
    ['DaemonSet', 'concepts/workloads/controllers/daemonset/', 'daemonset one pod per node'],
    ['Jobs', 'concepts/workloads/controllers/job/', 'job completions parallelism backoffLimit ttlSecondsAfterFinished'],
    ['Services', 'concepts/services-networking/service/', 'service clusterip nodeport loadbalancer externalname selector targetPort headless'],
    ['Ingress', 'concepts/services-networking/ingress/', 'ingress host path pathType tls ingressClassName'],
    ['Network policies', 'concepts/services-networking/network-policies/', 'networkpolicy ingress egress podSelector namespaceSelector ipBlock default deny'],
    ['ConfigMaps', 'concepts/configuration/configmap/', 'configmap env envFrom volume mount data binaryData immutable'],
    ['Secrets', 'concepts/configuration/secret/', 'secret opaque tls dockerconfigjson base64 stringData mount'],
    ['Resource quotas', 'concepts/policy/resource-quotas/', 'resourcequota namespace limit count pods requests.cpu'],
    ['Limit ranges', 'concepts/policy/limit-range/', 'limitrange default request limit min max per container'],
    ['Taints and tolerations', 'concepts/scheduling-eviction/taint-and-toleration/', 'taint toleration NoSchedule NoExecute PreferNoSchedule effect'],
    ['Assigning pods to nodes', 'concepts/scheduling-eviction/assign-pod-node/', 'nodeSelector node affinity pod affinity anti-affinity nodeName'],
    ['Persistent volumes', 'concepts/storage/persistent-volumes/', 'pv pvc persistentvolumeclaim accessModes reclaimPolicy storageClassName volumeMode'],
    ['Using RBAC authorization', 'reference/access-authn-authz/rbac/', 'role rolebinding clusterrole clusterrolebinding verbs resources subjects'],
    ['Pod Security Admission', 'concepts/security/pod-security-admission/', 'pod security admission namespace label enforce audit warn baseline restricted privileged'],
    ['Configure service accounts', 'tasks/configure-pod-container/configure-service-account/', 'serviceaccount token automount imagePullSecrets'],
    ['Pull an image from a private registry', 'tasks/configure-pod-container/pull-image-private-registry/', 'imagePullSecrets docker registry credentials docker-registry secret'],
    ['Back up and restore etcd', 'tasks/administer-cluster/configure-upgrade-etcd/', 'etcd snapshot save restore etcdctl etcdutl backup'],
    ['Safely drain a node', 'tasks/administer-cluster/safely-drain-node/', 'drain cordon uncordon evict node maintenance'],
    ['Pod disruption budgets', 'tasks/run-application/configure-pdb/', 'pdb minAvailable maxUnavailable voluntary disruption'],
    ['Horizontal Pod Autoscaling', 'tasks/run-application/horizontal-pod-autoscale/', 'hpa autoscale cpu utilization metrics scale min max replicas'],
    ['Custom resources (CRD)', 'tasks/extend-kubernetes/custom-resources/custom-resource-definitions/', 'crd customresourcedefinition schema group versions'],
    ['Kustomize', 'tasks/manage-kubernetes-objects/kustomization/', 'kustomize kustomization.yaml overlay patch namePrefix resources base'],
    ['JSONPath support', 'reference/kubectl/jsonpath/', 'jsonpath output range filter custom-columns'],
    ['kubectl quick reference', 'reference/kubectl/quick-reference/', 'kubectl cheat sheet commands alias autocomplete apply get describe logs exec'],
    ['Static Pods', 'tasks/configure-pod-container/static-pod/', 'static pod manifest directory kubelet staticPodPath /etc/kubernetes/manifests'],
    ['Upgrading kubeadm clusters', 'tasks/administer-cluster/kubeadm/kubeadm-upgrade/', 'kubeadm upgrade plan apply node control plane version skew'],
    ['Configure a security context', 'tasks/configure-pod-container/security-context/', 'securityContext runAsUser runAsNonRoot capabilities readOnlyRootFilesystem fsGroup privileged'],
    ['Volumes', 'concepts/storage/volumes/', 'volume emptyDir hostPath projected configMap secret mount'],
    ['Storage classes', 'concepts/storage/storage-classes/', 'storageclass provisioner volumeBindingMode allowVolumeExpansion default']
  ].map(function (r) { return { t: r[0], u: K + r[1], k: r[2] }; });
  function ix(title) { for (var i = 0; i < INDEX.length; i++) if (INDEX[i].t === title) return i; throw new Error('craft index: ' + title); }
  // [question, answer page title, where in the page to look]
  var HUNT = [
    ['You need a Pod that runs a setup step to completion before the app container starts.', 'Init containers', 'the example Pod with an initContainers list'],
    ['A container keeps being restarted: find the page that defines the three kinds of probe and their fields.', 'Liveness, readiness and startup probes', 'the "Define a liveness command" and "httpGet" examples'],
    ['You must keep a node out of scheduling and move its Pods before maintenance.', 'Safely drain a node', 'the kubectl drain command and its flags'],
    ['Save a point-in-time copy of etcd and bring it back.', 'Back up and restore etcd', 'the snapshot save and restore sections'],
    ['Allow only some Pods to reach a database Pod: which object, and what does the default look like?', 'Network policies', 'the NetworkPolicy resource and default deny examples'],
    ['A Pod must pull from a private registry. Find the Secret type and the field on the Pod.', 'Pull an image from a private registry', 'the docker-registry Secret and imagePullSecrets example'],
    ['Limit how many Pods and how much CPU a namespace may use.', 'Resource quotas', 'the example ResourceQuota objects'],
    ['Give each container in a namespace a default request and limit.', 'Limit ranges', 'the default and defaultRequest fields'],
    ['Run a container as a non-root user with a read-only root filesystem.', 'Configure a security context', 'the securityContext fields in the Pod spec examples'],
    ['Keep a node pool for special Pods: how do you repel everything else, and let some Pods in?', 'Taints and tolerations', 'the taint command and the tolerations example'],
    ['Pin a Pod to nodes that carry a label.', 'Assigning pods to nodes', 'the nodeSelector section'],
    ['Create a PersistentVolumeClaim and read its access modes.', 'Persistent volumes', 'the PersistentVolumeClaims and access modes sections'],
    ['Give a subject read-only access to Pods in one namespace.', 'Using RBAC authorization', 'the Role and RoleBinding examples'],
    ['Enforce the baseline Pod Security Standard on a namespace with a label.', 'Pod Security Admission', 'the namespace label format'],
    ['Print only the names of all Pods with a JSONPath expression.', 'JSONPath support', 'the range and path examples'],
    ['Upgrade the control plane with kubeadm: which commands and in what order?', 'Upgrading kubeadm clusters', 'the control plane upgrade steps'],
    ['A kubelet reads Pod definitions from a directory on the node.', 'Static Pods', 'the static pod path configuration'],
    ['Keep at least two replicas up during voluntary disruptions.', 'Pod disruption budgets', 'minAvailable in the example PDB']
  ].map(function (r) { return { q: r[0], a: ix(r[1]), where: r[2] }; });
  function docs(text) { var out = []; try { jsyaml.loadAll(text, function (d) { if (d) out.push(d); }); } catch (e) { return { err: String(e.message || e).split('\n')[0], line: e.mark ? e.mark.line + 1 : null }; } return { docs: out }; }
  function get(o, p) { return String(p).split('.').reduce(function (a, k) { return a == null ? a : a[k]; }, o); }
  function res(t, f) { var d = docs(t); if (d.err) return { ok: false, why: 'YAML error: ' + d.err }; return f(d.docs); }
  var DEP = function (spec, tpl) { return ['apiVersion: apps/v1', 'kind: Deployment', 'metadata:', '  name: web', 'spec:', '  replicas: 2', '  selector:', '    matchLabels:', '      app: web', '  template:', '    metadata:', '      labels:', '        app: web', '    spec:'].concat(tpl).join('\n') + '\n'; };
  var YAMLS = [
    { id: 'y-spec-indent', title: 'The containers list fell out of the Pod spec', par: 45, tip: 'In vim: visual-select the lines (V, then j), then press > to indent. Use :set sw=2 et first.',
      text: DEP(0, ['    containers:', '    - name: web', '      image: nginx:1.27']).replace('    spec:\n    containers:', '    spec:\n    containers:'),
      check: function (t) { return res(t, function (d) { var c = get(d[0], 'spec.template.spec.containers'); return Array.isArray(c) && c[0] && c[0].image === 'nginx:1.27' ? { ok: true } : { ok: false, why: 'containers must sit under spec.template.spec' }; }); }, fix: 'Indent the three container lines by two spaces so they sit under the template\'s spec.' },
    { id: 'y-tabs', title: 'A tab character crept in', par: 45, tip: 'YAML forbids tabs. In vim: :set et then :retab, or :%s/\\t/  /g.',
      text: 'apiVersion: v1\nkind: Pod\nmetadata:\n  name: tabby\nspec:\n\tcontainers:\n\t- name: c\n\t  image: nginx:1.27\n',
      check: function (t) { return /\t/.test(t) ? { ok: false, why: 'The text still contains a tab character.' } : res(t, function (d) { return get(d[0], 'spec.containers.0.image') === 'nginx:1.27' ? { ok: true } : { ok: false, why: 'The Pod should keep its container and image.' }; }); }, fix: 'Replace each tab with two spaces (keep the relative depth).' },
    { id: 'y-dash', title: 'The container is a map, not a list item', par: 40, tip: 'A list item needs "- ". In vim: move to the line, I (insert at line start), type "- ".',
      text: 'apiVersion: v1\nkind: Pod\nmetadata:\n  name: p\nspec:\n  containers:\n    name: c\n    image: nginx:1.27\n',
      check: function (t) { return res(t, function (d) { var c = get(d[0], 'spec.containers'); return Array.isArray(c) && c[0] && c[0].name === 'c' && c[0].image === 'nginx:1.27' ? { ok: true } : { ok: false, why: 'spec.containers must be a list.' }; }); }, fix: 'Start the first line of the container with "- " and align the next key with "name".' },
    { id: 'y-types', title: 'Numbers where text is required, text where a number is required', par: 60, tip: 'An env value must be a string; replicas and ports are numbers. Quote 8080, unquote "2".',
      text: 'apiVersion: apps/v1\nkind: Deployment\nmetadata:\n  name: api\nspec:\n  replicas: "2"\n  selector:\n    matchLabels:\n      app: api\n  template:\n    metadata:\n      labels:\n        app: api\n    spec:\n      containers:\n      - name: api\n        image: nginx:1.27\n        ports:\n        - containerPort: "80"\n        env:\n        - name: PORT\n          value: 8080\n',
      check: function (t) { return res(t, function (d) { var x = d[0]; if (typeof get(x, 'spec.replicas') !== 'number') return { ok: false, why: 'replicas must be a number.' }; var c = get(x, 'spec.template.spec.containers.0'); if (!c || typeof c.ports[0].containerPort !== 'number') return { ok: false, why: 'containerPort must be a number.' }; if (typeof c.env[0].value !== 'string') return { ok: false, why: 'An env value must be a string (quote it).' }; return { ok: true }; }); }, fix: 'replicas: 2, containerPort: 80, value: "8080".' },
    { id: 'y-three-images', title: 'Change the image tag in three places', par: 40, tip: 'In vim: :%s/1.20/1.27/g changes every match at once. Check with :%s/1.20//gn (counts, changes nothing).',
      text: 'apiVersion: v1\nkind: Pod\nmetadata:\n  name: trio\nspec:\n  initContainers:\n  - name: init\n    image: nginx:1.20\n  containers:\n  - name: a\n    image: nginx:1.20\n  - name: b\n    image: nginx:1.20\n',
      check: function (t) { return res(t, function (d) { var s = d[0].spec, all = [s.initContainers[0], s.containers[0], s.containers[1]]; return all.every(function (c) { return c.image === 'nginx:1.27'; }) ? { ok: true } : { ok: false, why: 'Every container (including the init container) must use nginx:1.27.' }; }); }, fix: ':%s/nginx:1.20/nginx:1.27/g' },
    { id: 'y-selector', title: 'The selector does not match the Pod template labels', par: 40, tip: 'The Deployment selects Pods by labels; the template must carry the same ones.',
      text: DEP(0, ['      containers:', '      - name: web', '        image: nginx:1.27']).replace('        app: web\n    spec:', '        app: webapp\n    spec:'),
      check: function (t) { return res(t, function (d) { var m = get(d[0], 'spec.selector.matchLabels.app'), l = get(d[0], 'spec.template.metadata.labels.app'); return m && m === l ? { ok: true } : { ok: false, why: 'selector.matchLabels and template labels must agree.' }; }); }, fix: 'Make both say app: web (or both webapp).' },
    { id: 'y-separator', title: 'Two objects in one file, no separator', par: 45, tip: 'Separate documents with a line that holds only ---. In vim: o to open a line, type ---.',
      text: 'apiVersion: apps/v1\nkind: Deployment\nmetadata:\n  name: web\nspec:\n  replicas: 1\n  selector:\n    matchLabels:\n      app: web\n  template:\n    metadata:\n      labels:\n        app: web\n    spec:\n      containers:\n      - name: web\n        image: nginx:1.27\napiVersion: v1\nkind: Service\nmetadata:\n  name: web\nspec:\n  selector:\n    app: web\n  ports:\n  - port: 80\n',
      check: function (t) { return res(t, function (d) { var kinds = d.map(function (x) { return x.kind; }).join(','); return kinds === 'Deployment,Service' ? { ok: true } : { ok: false, why: 'The file must hold two documents: a Deployment and a Service (found: ' + (kinds || 'none') + ').' }; }); }, fix: 'Insert a line with --- between the two objects.' },
    { id: 'y-resources', title: 'Add requests and limits to the container', par: 60, tip: 'Type once, copy the shape: yy to copy a line, p to paste, then edit. Keep the indentation of the siblings.',
      text: 'apiVersion: v1\nkind: Pod\nmetadata:\n  name: sized\nspec:\n  containers:\n  - name: app\n    image: nginx:1.27\n',
      check: function (t) { return res(t, function (d) { var r = get(d[0], 'spec.containers.0.resources'); return r && get(r, 'requests.cpu') === '100m' && get(r, 'limits.memory') === '128Mi' ? { ok: true } : { ok: false, why: 'Need resources.requests.cpu: 100m and resources.limits.memory: 128Mi on the container.' }; }); }, fix: 'resources:\\n  requests:\\n    cpu: 100m\\n  limits:\\n    memory: 128Mi   (under the container, aligned with image).' },
    { id: 'y-duplicate', title: 'A key appears twice', par: 40, tip: 'Most parsers reject (or silently keep the last of) duplicate keys. In vim: dd deletes the extra line.',
      text: 'apiVersion: v1\nkind: Pod\nmetadata:\n  name: dup\nspec:\n  containers:\n  - name: c\n    image: nginx:1.26\n    image: nginx:1.27\n',
      check: function (t) { return res(t, function (d) { return get(d[0], 'spec.containers.0.image') === 'nginx:1.27' ? { ok: true } : { ok: false, why: 'Keep one image line: nginx:1.27.' }; }); }, fix: 'Delete the nginx:1.26 line.' },
    { id: 'y-targetport', title: 'The Service sends traffic to the wrong port', par: 45, tip: 'The container listens on 80 (see the comment). targetPort is the container side.',
      text: '# the app container listens on port 80\napiVersion: v1\nkind: Service\nmetadata:\n  name: web\nspec:\n  selector:\n    app: web\n  ports:\n  - port: 8080\n    targetPort: 8080\n',
      check: function (t) { return res(t, function (d) { var p = get(d[0], 'spec.ports.0'); return p && p.port === 8080 && p.targetPort === 80 ? { ok: true } : { ok: false, why: 'Keep port: 8080 and set targetPort to 80.' }; }); }, fix: 'targetPort: 80' },
    { id: 'y-env-misaligned', title: 'A list item is misaligned', par: 45, tip: 'List items under one key must start at the same column. In vim: 1 space too far? Use < to shift left, > right.',
      text: 'apiVersion: v1\nkind: Pod\nmetadata:\n  name: envy\nspec:\n  containers:\n  - name: c\n    image: nginx:1.27\n    env:\n    - name: MODE\n      value: "prod"\n     - name: LEVEL\n      value: "info"\n',
      check: function (t) { return res(t, function (d) { var e = get(d[0], 'spec.containers.0.env'); return Array.isArray(e) && e.length === 2 && e[1].name === 'LEVEL' && e[1].value === 'info' ? { ok: true } : { ok: false, why: 'The env list needs both MODE and LEVEL.' }; }); }, fix: 'Align the second "- name" with the first (4 spaces) and its value with "name".' }
  ];
  KL.craft = KL.craft || {}; KL.craft.INDEX = INDEX; KL.craft.HUNT = HUNT; KL.craft.YAMLS = YAMLS; KL.craft.docs = docs;
})(typeof window !== 'undefined' ? window : globalThis);
