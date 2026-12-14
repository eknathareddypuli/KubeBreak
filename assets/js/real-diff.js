/* "On a real cluster": for each lab, the specific things you will see differently outside the simulator, so practice does not turn into a wrong habit.
   Notes are chosen from the lab's own text (objects, commands, flags), plus two that apply everywhere. Shown in the lab (About, next to the fidelity badge) and on the Fidelity page.
   This is guidance on differences, not a claim that the simulator matches a real cluster. */
(function (root) {
  'use strict';
  var KL = root.KL = root.KL || {};
  // id, regex over the lab text, title, what the simulator does, what a real cluster does
  var RULES = [
    ['time', null, 'Waiting', 'Pods become Ready in a couple of simulated seconds.', 'Image pulls, scheduling and probes take seconds to minutes. Use `kubectl get pods -w` or `kubectl rollout status` and wait for the state instead of assuming.'],
    ['names', null, 'Names, IPs and order', 'Generated names and IPs are stable within a session, and lists come back in a fixed order.', 'Pod suffixes are random, IPs come from the pod CIDR, and ordering can differ between runs. Copy names from `kubectl get`, never type them from memory.'],
    ['hpa', /HorizontalPodAutoscaler|\bhpa\b|autoscale|kubectl top|metrics-server/i, 'Metrics and autoscaling', 'CPU and memory numbers are synthetic and appear immediately.', 'Needs metrics-server. `kubectl top` shows `error: Metrics API not available` without it, an HPA shows `<unknown>`, scale-up is checked about every 15 s, and scale-down waits several minutes (stabilisation window).'],
    ['netpol', /NetworkPolicy|netpol/i, 'NetworkPolicy enforcement', 'Policies are always enforced, and DNS must be allowed by an egress policy as on a real cluster.', 'Only a CNI that implements policies (Calico, Cilium, and others) enforces them. A plain kind cluster using the default CNI accepts the objects and enforces nothing, so a "blocked" test can pass for the wrong reason.'],
    ['curl', /\bcurl\b|\bwget\b|nslookup|\bnc\b/, 'Network tests', 'curl, wget and nslookup from a pod are answered by the model, with no packets.', 'Tools exist only if the image has them (busybox usually does, minimal images often do not). Timeouts take as long as the client waits: add `--max-time 3` or `-m 3`.'],
    ['ingress', /Ingress|Gateway|HTTPRoute/, 'Ingress and Gateway', 'The objects are validated; no traffic is served.', 'Needs a controller (ingress-nginx, Traefik, a Gateway implementation) and often a load balancer. Check the controller pods and the class name before debugging the object.'],
    ['storage', /PersistentVolume|PVC|StorageClass|volumeClaimTemplate|storageClassName/, 'Volumes and storage classes', 'Binding is modelled; there are no real volumes or data.', 'A provisioner has to exist. Binding mode `WaitForFirstConsumer` keeps a claim Pending until a pod uses it, expansion needs a driver that supports it, and data survives only as long as the reclaim policy lets it.'],
    ['node', /\bssh\b|systemctl|journalctl|crictl|\/etc\/kubernetes|\/var\/lib/, 'Working on a node', 'ssh, systemctl, journalctl and crictl follow a scripted flow for the lab.', 'You need real access to the node (in kind: `docker exec -it <node> bash`). Commands print much more, need sudo, and a mistyped path in a static-pod manifest takes the component down for real.'],
    ['kubeadm', /kubeadm/, 'kubeadm and upgrades', 'Packages and versions are flags; each step takes no time.', 'Upgrades download packages and images, take minutes per node, restart components, and should be preceded by an etcd backup and a read of the release notes. Upgrade one minor version at a time.'],
    ['etcd', /etcdctl|etcd/, 'etcd and backups', 'etcdctl is scripted for the scenario.', 'etcdctl needs `ETCDCTL_API=3` and the endpoint and certificate flags (`--cacert --cert --key`). A restore writes a new data directory that you must point the etcd manifest at.'],
    ['cert', /openssl|CertificateSigningRequest|\bcsr\b|kubeconfig|client-certificate/i, 'Certificates and users', 'Keys, CSRs and certificates are fake PEM files that carry the subject.', 'Real openssl and a real cluster CA. Certificates expire, the signer name matters, and Kubernetes cannot revoke a client certificate: it is valid until it expires.'],
    ['drain', /\bdrain\b|cordon|PodDisruptionBudget|\bpdb\b/i, 'Drain and disruption', 'Eviction is immediate.', 'Pods get their termination grace period (often 30 s) and a PodDisruptionBudget can make a drain wait or refuse for as long as the budget says. DaemonSet pods need `--ignore-daemonsets`.'],
    ['rollout', /rollout|kubectl set image|maxSurge|maxUnavailable|RollingUpdate/, 'Rollouts', 'The rolling update steps are modelled on a fast clock.', 'New pods must pull the image and pass readiness before old ones go, so a bad image or probe stalls the rollout at the first new pod. `kubectl rollout status` tells you.'],
    ['cron', /CronJob|cronjob|schedule:/, 'Scheduled jobs', 'A CronJob run is triggered for you when the lab needs it.', 'Runs happen at the next matching minute. To test now, create a Job from it: `kubectl create job test --from=cronjob/name`.'],
    ['probe', /readinessProbe|livenessProbe|startupProbe|Probe/, 'Probes', 'Probe outcomes are inferred from the app and the probe path or port.', 'Probes run on a real clock (initialDelaySeconds, periodSeconds, failureThreshold), so a restart or an unready pod takes the time those numbers add up to.'],
    ['image', /ImagePullBackOff|ErrImagePull|image:|imagePullSecrets|registry/, 'Images', 'An image is "found" or "missing" by name and tag.', 'Pulling needs network access and credentials for private registries. The error text varies by registry (`not found`, `unauthorized`, `rate limit`). Read the event, not only the status.'],
    ['explain', /kubectl explain|jsonpath|custom-columns/, 'explain, jsonpath and output', '`kubectl explain` covers about 25 common kinds; jsonpath and custom-columns follow the real syntax.', 'Real `kubectl explain` documents every field of every kind, including CRDs, and `--recursive` prints whole trees. Output columns and ordering vary a little between kubectl versions.'],
    ['security', /seccomp|AppArmor|privileged|securityContext|PodSecurity|pod-security|runAsNonRoot|capabilities/i, 'Security settings', 'Pod Security labels are enforced; settings such as seccomp and AppArmor are accepted but not enforced.', 'The kernel enforces them: an image that needs root, a writable filesystem or a capability fails to start under `restricted`, often with an error only in the container log.'],
    ['scan', /trivy|falco|kube-bench|audit/i, 'Scanners and audit', 'Scanner and audit output is canned for the scenario.', 'Real tools print much longer output, change with their database date, and need network access for updates. Learn to filter (severity, namespace, rule).'],
    ['context', /kubectl config|use-context|set-context|--context|kubeconfig/, 'Contexts and kubeconfig', 'Contexts live in the simulator\'s session.', 'They are edited in `~/.kube/config` (or `$KUBECONFIG`) and stay after the terminal closes. The current context decides where every later command lands.'],
    ['rbac', /\bRole\b|ClusterRole|RoleBinding|can-i|ServiceAccount|--as[ =]/, 'RBAC', 'Roles, bindings and `auth can-i` are modelled; aggregated roles and non-resource URLs may be incomplete.', 'Authorization is evaluated by the real API server, including aggregation rules and built-in roles such as `view`, `edit` and `admin`. Test with `kubectl auth can-i --as=...`.'],
    ['ds', /DaemonSet|StatefulSet/, 'DaemonSets and StatefulSets', 'Ordered start and per-node placement are modelled.', 'StatefulSet pods start one at a time and wait for the previous one to be Ready, so a stuck `-0` pod blocks `-1`. Real DaemonSets also honour node taints and `updateStrategy`.'],
    ['quota', /ResourceQuota|LimitRange/, 'Quota and limits', 'Quota and LimitRange are enforced at creation.', 'Same rule, but the error text and the objects that count (pods, services, PVCs) differ by version. `kubectl describe quota` shows used against hard.'],
    ['debug', /kubectl debug|ephemeral|exec -it|kubectl cp|port-forward|\bproxy\b/, 'Interactive tools', 'Exec, cp and port-forward are scripted; `kubectl debug` is limited and the editor is a stub.', 'Interactive shells, port-forward sessions and `kubectl edit` (it opens your `$EDITOR`) behave like normal terminal programs and can hang until you quit them.']
  ];
  function textOf(lab) { try { return JSON.stringify([lab.setup, lab.setupCmds, lab.solution, lab.files, lab.tasks.map(function (t) { return t.assert; })]) + ' ' + lab.story + ' ' + lab.title; } catch (e) { return String(lab.title || ''); } }
  var cache = {};
  function notes(lab) {
    if (cache[lab.id]) return cache[lab.id];
    var txt = textOf(lab), out = [];
    RULES.forEach(function (r) { if (!r[1] || r[1].test(txt)) out.push({ id: r[0], title: r[2], sim: r[3], real: r[4] }); });
    var always = out.filter(function (n) { return n.id === 'time' || n.id === 'names'; }), spec = out.filter(function (n) { return n.id !== 'time' && n.id !== 'names'; });
    return (cache[lab.id] = always.slice(0, 1).concat(spec.slice(0, 5)).concat(spec.length ? [] : always.slice(1)));
  }
  KL.realDiff = { rules: RULES, notes: notes };

  if (typeof document === 'undefined' || !root.addEventListener) return;
  function esc(s) { return String(s).replace(/[&<>"]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]; }); }
  function md(s) { return esc(s).replace(/`([^`]+)`/g, '<code>$1</code>'); }
  function rows(list) { return list.map(function (n) { return '<div class="rd2-row"><b>' + esc(n.title) + '</b><p><span class="rd2-k">Simulator</span> ' + md(n.sim) + '</p><p><span class="rd2-k rd2-r">Real cluster</span> ' + md(n.real) + '</p></div>'; }).join(''); }
  function inLab() {
    var r = KL.runner && KL.runner.cur && KL.runner.cur(); if (!r || !r.lab || document.querySelector('.lr-real')) return;
    var host = document.querySelector('.lr-about') || document.querySelector('.lr-left .lr-chips'); if (!host) return;
    var list = notes(r.lab), d = document.createElement('details'); d.className = 'lr-real';
    d.innerHTML = '<summary>On a real cluster: ' + list.length + ' difference' + (list.length === 1 ? '' : 's') + ' to know</summary>' + rows(list) + '<p class="rd2-foot"><a href="#fidelity">How faithful is the simulator?</a></p>';
    host.parentNode.insertBefore(d, host.nextSibling);
  }
  root.addEventListener('kl:runner', function () { [200, 700, 1500].forEach(function (ms) { setTimeout(inLab, ms); }); });
  KL.route && KL.route('fidelity', function () {
    var pg = document.getElementById('page-fidelity'); if (!pg || document.getElementById('rd2Root')) return;
    var s = document.createElement('div'); s.className = 'section-wrap'; s.id = 'rd2Root'; s.innerHTML = '<div class="rd2-all"><h3 class="fid-h">What you will see differently on a real cluster</h3><p class="fid-p">Each lab also lists the ones that apply to it under <b>About this lab</b>. Use these as a checklist when you move to a kind cluster or a work cluster.</p>' + rows(RULES.map(function (x) { return { title: x[2], sim: x[3], real: x[4] }; })) + '</div>';
    pg.appendChild(s);
  });
})(typeof window !== 'undefined' ? window : globalThis);
