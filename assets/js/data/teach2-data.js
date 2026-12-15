/* Teaching practice sets: predict the outcome, spot the bug in a manifest, type the command. Original items, written for KubeDrill.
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
})(typeof window !== 'undefined' ? window : globalThis);
