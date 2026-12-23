/* Teaching practice sets: predict the outcome, spot the bug in a manifest, type the command. Original items, written for KubeBreak.
   Predict: ans is ok (prints data), error (fails with a message) or empty (succeeds but shows nothing / <none>).
   Bugs: the learner picks the line that is wrong. Speed: need = tokens that must all be present (any order); "a|b" accepts either. */
(function (root) {
  var KL = root.KL = root.KL || {};
  KL.teach2 = {
    predict: [
      { cmd: 'kubectl get pods', ctx: 'A brand-new namespace with nothing deployed yet.', ans: 'empty', why: 'Listing a type with no objects succeeds and prints "No resources found". It is not an error.' },
      { cmd: 'kubectl get pod nosuch', ctx: 'No pod named nosuch exists in the namespace.', ans: 'error', why: 'Asking for one named object that does not exist is an error: pods "nosuch" not found.' },
      { cmd: 'kubectl delete pod nosuch --ignore-not-found', ctx: 'No pod named nosuch exists.', ans: 'empty', why: '--ignore-not-found turns the missing object into a silent success, so nothing is printed.' },
      { cmd: 'kubectl create deployment web --image=nginx', ctx: 'Run it a second time; Deployment web already exists.', ans: 'error', why: 'create (unlike apply) refuses to overwrite: it fails with AlreadyExists.' },
      { cmd: 'kubectl get endpoints web', ctx: 'Service web exists, but its selector matches no pod labels.', ans: 'empty', why: 'The command works and shows the object, but ENDPOINTS reads <none>. This is the classic "Service has no endpoints" sign.' },
      { cmd: "kubectl get svc web -o jsonpath='{.spec.ports[0].port}'", ctx: 'Service web exposes port 80.', ans: 'ok', why: 'JSONPath prints just the value, 80, with no newline and no header.' },
      { cmd: 'kubectl get pods -l app=web', ctx: 'The pods carry the label app=webapp, not app=web.', ans: 'empty', why: 'Label selectors match exactly. No match is "No resources found", not an error.' },
      { cmd: 'kubectl set image deployment/web web=nginx:1.26', ctx: 'The container in the Deployment is named app, not web.', ans: 'error', why: 'set image names the container before the equals sign; a wrong name fails with "unable to find container named web".' },
      { cmd: 'kubectl top pods', ctx: 'The cluster has no metrics-server installed.', ans: 'error', why: 'top reads the Metrics API; without metrics-server you get "Metrics API not available".' },
      { cmd: "kubectl patch configmap app -p '{\"data\":{\"a\":\"2\"}}'", ctx: 'ConfigMap app has immutable: true.', ans: 'error', why: 'The data of an immutable ConfigMap cannot change; the API rejects the patch.' },
      { cmd: 'kubectl rollout status deployment/web', ctx: 'Deployment web is healthy with all replicas available.', ans: 'ok', why: 'It prints that the rollout has finished successfully and returns at once.' },
      { cmd: 'kubectl logs job-pod', ctx: 'The container ran, exited 0 and wrote nothing to stdout.', ans: 'empty', why: 'No output is not an error: the log exists but is empty.' }
    ],
    bugs: [
      { title: 'Deployment that creates no pods', lines: ['apiVersion: apps/v1', 'kind: Deployment', 'metadata:', '  name: web', 'spec:', '  selector:', '    matchLabels:', '      app: web', '  template:', '    metadata:', '      labels:', '        app: webapp', '    spec:', '      containers:', '      - name: web', '        image: nginx:1.25'], bug: 12, why: 'The selector says app: web but the template labels the pods app: webapp. The API rejects it because the selector must match the template labels.' },
      { title: 'Service that sends traffic nowhere', lines: ['apiVersion: v1', 'kind: Service', 'metadata:', '  name: web', 'spec:', '  selector:', '    app: web', '  ports:', '  - port: 80', '    targetPort: http', '# the pod declares: ports: [{name: web, containerPort: 8080}]'], bug: 10, why: 'targetPort: http names a container port called http, but the pod calls it web (8080). Use targetPort: web or 8080.' },
      { title: 'Pod that the scheduler rejects', lines: ['apiVersion: v1', 'kind: Pod', 'metadata:', '  name: calc', 'spec:', '  containers:', '  - name: calc', '    image: busybox:1.36', '    resources:', '      requests:', '        cpu: 500m', '      limits:', '        cpu: 100m'], bug: 11, why: 'A request may not exceed the limit: 500m requested against a 100m limit is invalid.' },
      { title: 'CronJob that never schedules', lines: ['apiVersion: batch/v1', 'kind: CronJob', 'metadata:', '  name: report', 'spec:', '  schedule: "*/5 * * *"', '  jobTemplate:', '    spec:', '      template:', '        spec:', '          restartPolicy: OnFailure', '          containers:', '          - name: r', '            image: busybox:1.36'], bug: 6, why: 'A cron schedule has five fields (minute hour day month weekday). This one has four.' },
      { title: 'Ingress that is rejected', lines: ['apiVersion: networking.k8s.io/v1', 'kind: Ingress', 'metadata:', '  name: site', 'spec:', '  rules:', '  - http:', '      paths:', '      - path: /', '        pathType: prefix', '        backend:', '          service:', '            name: site', '            port:', '              number: 80'], bug: 10, why: 'pathType is case sensitive: it must be Prefix, Exact or ImplementationSpecific.' },
      { title: 'ConfigMap that fails to apply', lines: ['apiVersion: v1', 'kind: ConfigMap', 'metadata:', '  name: app', 'data:', '  MODE: prod', '  DEBUG: true'], bug: 7, why: 'ConfigMap data values must be strings. Unquoted true is a YAML boolean; write "true".' },
      { title: 'Probe with a bad delay', lines: ['apiVersion: v1', 'kind: Pod', 'metadata:', '  name: api', 'spec:', '  containers:', '  - name: api', '    image: nginx:1.25', '    readinessProbe:', '      httpGet:', '        path: /', '        port: 80', '      initialDelaySeconds: 5s'], bug: 13, why: 'initialDelaySeconds is a plain number of seconds. 5s is not an integer and the API rejects it.' },
      { title: 'Deployment with the wrong API group', lines: ['apiVersion: v1', 'kind: Deployment', 'metadata:', '  name: web', 'spec:', '  replicas: 2', '  selector:', '    matchLabels:', '      app: web'], bug: 1, why: 'Deployment lives in apps/v1. The core v1 group has no Deployment kind.' },
      { title: 'Rollout settings that cannot work', lines: ['apiVersion: apps/v1', 'kind: Deployment', 'metadata:', '  name: web', 'spec:', '  replicas: 3', '  strategy:', '    type: RollingUpdate', '    rollingUpdate:', '      maxSurge: 0', '      maxUnavailable: 0'], bug: 11, why: 'maxSurge and maxUnavailable cannot both be 0: the rollout could never replace a pod.' },
      { title: 'Pod that refuses to start', lines: ['apiVersion: v1', 'kind: Pod', 'metadata:', '  name: app', 'spec:', '  securityContext:', '    runAsNonRoot: true', '    runAsUser: 0', '  containers:', '  - name: app', '    image: nginx:1.25'], bug: 8, why: 'runAsNonRoot: true forbids user 0 (root). Use a non-zero runAsUser such as 1000.' },
      { title: 'Job with an invalid restart policy', lines: ['apiVersion: batch/v1', 'kind: Job', 'metadata:', '  name: once', 'spec:', '  template:', '    spec:', '      restartPolicy: Always', '      containers:', '      - name: once', '        image: busybox:1.36'], bug: 8, why: 'A Job pod must use OnFailure or Never. Always would restart a finished container forever.' }
    ],
    speed: [
      { q: 'Create Deployment web with image nginx:1.25 and 3 replicas.', need: ['create', 'deployment|deploy', 'web', '--image=nginx:1.25', '--replicas=3'] },
      { q: 'Expose Deployment web as a Service on port 80.', need: ['expose', 'deployment|deploy', 'web', '--port=80'] },
      { q: 'Scale Deployment web to 5 replicas.', need: ['scale', 'web', '--replicas=5'] },
      { q: 'Roll Deployment web back to its previous revision.', need: ['rollout', 'undo', 'web'] },
      { q: 'Change the image of container web in Deployment web to nginx:1.26.', need: ['set', 'image', 'web', 'web=nginx:1.26'] },
      { q: 'Create namespace dev.', need: ['create', 'namespace|ns', 'dev'] },
      { q: 'Label pod p1 with env=prod.', need: ['label', 'p1', 'env=prod'] },
      { q: 'Run pod b with image busybox that sleeps for 3600 seconds.', need: ['run', 'b', '--image=busybox', 'sleep', '3600'] },
      { q: 'Print the YAML for a Deployment web (nginx) without creating it.', need: ['create', 'deployment|deploy', 'web', '--image=nginx', '--dry-run=client', '-o=yaml|-oyaml'] },
      { q: 'Show the documentation for pod.spec.containers.livenessProbe.', need: ['explain', 'pod.spec.containers.livenessProbe'] },
      { q: 'Can user jane create pods? (one command)', need: ['auth', 'can-i', 'create', 'pods|pod', '--as=jane'] },
      { q: 'Stop new pods landing on node worker1 (do not evict existing ones).', need: ['cordon', 'worker1'] },
      { q: 'Empty node worker1 for maintenance, ignoring DaemonSet pods.', need: ['drain', 'worker1', '--ignore-daemonsets'] },
      { q: 'Print only the node names with JSONPath.', need: ['get', 'nodes|node|no', '-o=jsonpath={.items[*].metadata.name}'] }
    ]
  };

  // Diff and explain: one manifest works, a copy fails. Pick the line that differs, then say what it breaks.
  // base = shared lines; at = 1-based index of the differing line; good / bad = that line in each copy; opts[0] is always the correct reason (shuffled on screen).
  KL.teach2.diffs = [
    { title: 'Service with no traffic', base: ['apiVersion: v1', 'kind: Service', 'metadata:', '  name: web', 'spec:', '  selector:', '', '  ports:', '  - port: 80', '# the pods carry the label app: web'], at: 7, good: '    app: web', bad: '    app: web-app', opts: ['The selector matches no pods, so the Service has no endpoints', 'The port is wrong, so the API server rejects the Service', 'The name is invalid, so the Service is never created'], why: 'A Service finds pods only by label. With no match, kubectl get endpoints shows <none> and requests time out.' },
    { title: 'Deployment that never starts', base: ['apiVersion: apps/v1', 'kind: Deployment', 'metadata: {name: api}', 'spec:', '  replicas: 2', '  selector: {matchLabels: {app: api}}', '  template:', '    metadata: {labels: {app: api}}', '    spec:', '      containers:', '      - name: api', ''], at: 12, good: '        image: nginx:1.25', bad: '        image: nginx:1.255', opts: ['The tag does not exist, so the pods stay in ErrImagePull and ImagePullBackOff', 'The tag is too old, so the node refuses to run it', 'The image name is missing, so the container has no command'], why: 'The image reference is checked only when the node pulls it. A missing tag fails at that moment, not when you apply.' },
    { title: 'Claim that stays Pending', base: ['apiVersion: v1', 'kind: PersistentVolumeClaim', 'metadata: {name: data}', 'spec:', '', '  accessModes: [ReadWriteOnce]', '  resources:', '    requests: {storage: 1Gi}'], at: 5, good: '  storageClassName: standard', bad: '  storageClassName: fast-ssd', opts: ['No StorageClass with that name exists, so nothing can provision the volume', 'The access mode conflicts with the class, so the claim is deleted', 'The size is too small, so the claim waits for more space'], why: 'kubectl describe pvc shows the event: storageclass.storage.k8s.io "fast-ssd" not found.' },
    { title: 'Ingress that answers 503', base: ['apiVersion: networking.k8s.io/v1', 'kind: Ingress', 'metadata: {name: site}', 'spec:', '  rules:', '  - http:', '      paths:', '      - path: /', '        pathType: Prefix', '        backend:', '          service:', '            name: site', '            port:', '', '# Service site exposes port 80'], at: 14, good: '              number: 80', bad: '              number: 8080', opts: ['The backend port is not a port of the Service, so the controller has no upstream', 'The path is wrong, so every request returns 404', 'The pathType is invalid, so the Ingress is rejected'], why: 'Ingress backends name a Service port. A port the Service does not expose leaves the controller with no endpoint to send traffic to.' },
    { title: 'Pod that cannot be placed', base: ['apiVersion: v1', 'kind: Pod', 'metadata: {name: job}', 'spec:', '  nodeSelector:', '', '  containers:', '  - name: job', '    image: busybox:1.36', '# nodes are labelled disktype=ssd'], at: 6, good: '    disktype: ssd', bad: '    disktype: nvme', opts: ['No node has that label value, so the pod stays Pending (FailedScheduling)', 'The label key is reserved, so the API server rejects the pod', 'The image does not support that disk type, so it crashes'], why: 'nodeSelector is a hard requirement. kubectl describe pod shows "didn\'t match Pod\'s node affinity/selector".' },
    { title: 'Policy that silently blocks everything out', base: ['apiVersion: networking.k8s.io/v1', 'kind: NetworkPolicy', 'metadata: {name: lock}', 'spec:', '  podSelector: {}', '', '  ingress:', '  - from:', '    - podSelector: {}'], at: 6, good: '  policyTypes: [Ingress]', bad: '  policyTypes: [Ingress, Egress]', opts: ['Egress is now restricted with no egress rules, so all outbound traffic, DNS included, is dropped', 'Ingress is now open to the whole cluster', 'The policy is rejected because Egress needs a port list'], why: 'Listing a type switches that direction to default-deny. With no egress rule allowed, nothing may leave the pod.' },
    { title: 'Pod that keeps being OOMKilled', base: ['apiVersion: v1', 'kind: Pod', 'metadata: {name: cache}', 'spec:', '  containers:', '  - name: cache', '    image: redis:7', '    resources:', '      limits:', ''], at: 10, good: '        memory: 256Mi', bad: '        memory: 16Mi', opts: ['The limit is smaller than the process needs, so the kernel kills it (OOMKilled)', 'The unit is invalid, so the pod is rejected at apply time', 'The limit is larger than the node, so the pod stays Pending'], why: 'Exceeding a memory limit is fatal. kubectl describe pod shows Last State Terminated, Reason OOMKilled, exit code 137.' },
    { title: 'RoleBinding that grants nothing', base: ['apiVersion: rbac.authorization.k8s.io/v1', 'kind: RoleBinding', 'metadata: {name: reader, namespace: app}', 'subjects:', '- kind: ServiceAccount', '  name: ci', '', 'roleRef: {kind: Role, name: view, apiGroup: rbac.authorization.k8s.io}', '# the ServiceAccount ci lives in namespace dev'], at: 7, good: '  namespace: dev', bad: '  namespace: prod', opts: ['The subject points at a different ServiceAccount, so the real one gets no permissions', 'The Role is in the wrong namespace, so the binding is rejected', 'ServiceAccounts cannot be subjects of a RoleBinding'], why: 'A ServiceAccount is identified by namespace and name. dev:ci and prod:ci are two different identities. kubectl auth can-i --as=system:serviceaccount:dev:ci shows the result.' }
  ];

  // Spot the security hole: tap every risky line. A hole may span several lines (at = the lines that count as finding it). Original manifests.
  KL.teach2.sec = [
 {
  "title": "A debug pod for a node",
  "lines": [
   "apiVersion: v1",
   "kind: Pod",
   "metadata:",
   "  name: node-debug",
   "spec:",
   "  hostPID: true",
   "  containers:",
   "  - name: tools",
   "    image: registry.example.com/tools:2.3",
   "    securityContext:",
   "      privileged: true",
   "    volumeMounts:",
   "    - name: host-root",
   "      mountPath: /host",
   "  volumes:",
   "  - name: host-root",
   "    hostPath:",
   "      path: /"
  ],
  "holes": [
   {
    "at": [
     6
    ],
    "why": "hostPID shares the node's process list with the pod, so it can see and signal every process on the node."
   },
   {
    "at": [
     11
    ],
    "why": "privileged: true gives the container nearly all the node's capabilities and devices, which removes most container isolation."
   },
   {
    "at": [
     17,
     18
    ],
    "why": "Mounting the node's root directory (hostPath path: /) hands the pod the whole node filesystem, including kubelet credentials."
   }
  ]
 },
 {
  "title": "A web Deployment",
  "lines": [
   "apiVersion: apps/v1",
   "kind: Deployment",
   "metadata:",
   "  name: web",
   "spec:",
   "  replicas: 2",
   "  selector:",
   "    matchLabels:",
   "      app: web",
   "  template:",
   "    metadata:",
   "      labels:",
   "        app: web",
   "    spec:",
   "      containers:",
   "      - name: web",
   "        image: shop/web:latest",
   "        securityContext:",
   "          runAsUser: 0",
   "          allowPrivilegeEscalation: true",
   "          capabilities:",
   "            drop: [\"ALL\"]",
   "        ports:",
   "        - containerPort: 8080"
  ],
  "holes": [
   {
    "at": [
     17
    ],
    "why": "The latest tag is not pinned: a rebuild or a hijacked tag changes what runs, and you cannot tell which version was deployed. Pin a version or a digest."
   },
   {
    "at": [
     19
    ],
    "why": "runAsUser: 0 runs the process as root inside the container, so a container escape lands as root."
   },
   {
    "at": [
     20
    ],
    "why": "allowPrivilegeEscalation: true lets a process gain more privileges than its parent, for example through setuid binaries."
   }
  ]
 },
 {
  "title": "A CI binding",
  "lines": [
   "apiVersion: rbac.authorization.k8s.io/v1",
   "kind: ClusterRoleBinding",
   "metadata:",
   "  name: ci-admin",
   "subjects:",
   "- kind: ServiceAccount",
   "  name: default",
   "  namespace: ci",
   "roleRef:",
   "  kind: ClusterRole",
   "  name: cluster-admin",
   "  apiGroup: rbac.authorization.k8s.io"
  ],
  "holes": [
   {
    "at": [
     7
    ],
    "why": "Binding a role to the namespace's default ServiceAccount gives every pod in that namespace that role, because pods use it unless told otherwise."
   },
   {
    "at": [
     11
    ],
    "why": "cluster-admin is full control of the whole cluster. A CI job almost never needs more than a narrow Role in one namespace."
   }
  ]
 },
 {
  "title": "An application Role",
  "lines": [
   "apiVersion: rbac.authorization.k8s.io/v1",
   "kind: Role",
   "metadata:",
   "  name: app-role",
   "  namespace: payments",
   "rules:",
   "- apiGroups: [\"\"]",
   "  resources: [\"pods\", \"pods/log\"]",
   "  verbs: [\"get\", \"list\"]",
   "- apiGroups: [\"*\"]",
   "  resources: [\"*\"]",
   "  verbs: [\"*\"]",
   "- apiGroups: [\"\"]",
   "  resources: [\"pods/exec\"]",
   "  verbs: [\"create\"]",
   "- apiGroups: [\"\"]",
   "  resources: [\"configmaps\"]",
   "  verbs: [\"get\"]"
  ],
  "holes": [
   {
    "at": [
     10,
     11,
     12
    ],
    "why": "A rule with * for apiGroups, resources and verbs allows everything in the namespace, secrets included. List only what the app needs."
   },
   {
    "at": [
     14,
     15
    ],
    "why": "pods/exec lets the holder run commands inside any pod in the namespace, including pods that have secrets mounted."
   }
  ]
 },
 {
  "title": "A build pod",
  "lines": [
   "apiVersion: v1",
   "kind: Pod",
   "metadata:",
   "  name: builder",
   "spec:",
   "  hostNetwork: true",
   "  containers:",
   "  - name: build",
   "    image: builder:1.8",
   "    env:",
   "    - name: DB_PASSWORD",
   "      value: \"S3cr3t-pass!\"",
   "    - name: LOG_LEVEL",
   "      value: \"info\"",
   "    volumeMounts:",
   "    - name: docker",
   "      mountPath: /var/run/docker.sock",
   "  volumes:",
   "  - name: docker",
   "    hostPath:",
   "      path: /var/run/docker.sock"
  ],
  "holes": [
   {
    "at": [
     6
    ],
    "why": "hostNetwork puts the pod on the node's network, so it can reach node-local services and bypass NetworkPolicies meant for pods."
   },
   {
    "at": [
     11,
     12
    ],
    "why": "A plaintext password in the manifest ends up in version control and in anyone's kubectl get. Use a Secret (or an external secret store) instead."
   },
   {
    "at": [
     17,
     20,
     21
    ],
    "why": "Mounting the container runtime socket lets the pod start privileged containers on the node, which is equivalent to root on the node."
   }
  ]
 },
 {
  "title": "A database Service",
  "lines": [
   "apiVersion: v1",
   "kind: Service",
   "metadata:",
   "  name: postgres",
   "spec:",
   "  type: LoadBalancer",
   "  loadBalancerSourceRanges:",
   "  - 0.0.0.0/0",
   "  selector:",
   "    app: postgres",
   "  ports:",
   "  - port: 5432",
   "    targetPort: 5432"
  ],
  "holes": [
   {
    "at": [
     6
    ],
    "why": "type: LoadBalancer asks the cloud for a public address in front of a database. Databases belong behind a ClusterIP."
   },
   {
    "at": [
     7,
     8
    ],
    "why": "A source range of 0.0.0.0/0 lets the whole internet connect, so the database is open to anyone who finds the address."
   }
  ]
 },
 {
  "title": "A namespace policy",
  "lines": [
   "apiVersion: networking.k8s.io/v1",
   "kind: NetworkPolicy",
   "metadata:",
   "  name: allow-everything",
   "  namespace: payments",
   "spec:",
   "  podSelector: {}",
   "  policyTypes:",
   "  - Ingress",
   "  ingress:",
   "  - {}"
  ],
  "holes": [
   {
    "at": [
     10,
     11
    ],
    "why": "An ingress rule of {} matches every source, so every pod in the namespace accepts traffic from anywhere. A policy meant to restrict traffic should name its sources."
   }
  ]
 },
 {
  "title": "A config and an app pod",
  "lines": [
   "apiVersion: v1",
   "kind: ConfigMap",
   "metadata:",
   "  name: app-config",
   "data:",
   "  LOG_LEVEL: \"info\"",
   "  PUBLIC_URL: \"https://shop.example.com\"",
   "  DB_PASSWORD: \"hunter2\"",
   "---",
   "apiVersion: v1",
   "kind: Pod",
   "metadata:",
   "  name: app",
   "spec:",
   "  containers:",
   "  - name: app",
   "    image: shop/app:4.2.1",
   "    envFrom:",
   "    - configMapRef:",
   "        name: app-config",
   "    securityContext:",
   "      runAsNonRoot: true",
   "      readOnlyRootFilesystem: true",
   "      seccompProfile:",
   "        type: Unconfined"
  ],
  "holes": [
   {
    "at": [
     8
    ],
    "why": "ConfigMaps are not meant for secrets: they are not treated as sensitive, and anyone who can read ConfigMaps can read the password. Use a Secret."
   },
   {
    "at": [
     25
    ],
    "why": "seccompProfile type Unconfined turns off syscall filtering. The default RuntimeDefault profile blocks many dangerous calls."
   }
  ]
 }
];
})(typeof window !== 'undefined' ? window : globalThis);
