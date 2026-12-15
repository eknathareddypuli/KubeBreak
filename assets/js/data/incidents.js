/* Real-world incident library. Every entry is a PUBLIC incident with a primary source; the summaries are written in our own words
   (what happened, the chain of causes, what to take away) and each one points to labs that practise the same failure class.
   cat: k8s = cluster/control plane, containers = images/runtime, security = access/exposure.
   Checked by tests/incidents.test.js (ids, lab links, https sources, required fields). Add a new one by appending an object. */
(function (root) {
  'use strict';
  var KL = root.KL = root.KL || {};
  KL.incidentLib = [
    {
      id: 'reddit-pi-day-2023', cat: 'k8s', org: 'Reddit', date: '2023-03-14', title: 'The Pi-Day outage: an upgrade renamed a node label',
      what: 'Reddit was down for about five hours after a Kubernetes upgrade from 1.23 to 1.24. Pod networking stopped working across the cluster.',
      chain: [
        'Kubernetes 1.24 dropped the old `node-role.kubernetes.io/master` label in favour of `node-role.kubernetes.io/control-plane`.',
        'The Calico route reflectors were chosen by a selector on the old label, so after the upgrade no node matched and routes stopped being distributed.',
        'Rolling back was not an option: Kubernetes does not support downgrading a control plane, and the route-reflector setup was not stored anywhere they could re-apply.'
      ],
      lessons: [
        'Read the release notes for removed labels, APIs and flags, and search your own manifests and add-ons for each one before the upgrade.',
        'Anything that selects on a label is a hidden dependency. Keep add-on configuration in version control so it can be rebuilt.',
        'Plan a rebuild path, not a rollback: take an etcd snapshot, rehearse the upgrade on a copy first.'
      ],
      check: ['kubectl get nodes --show-labels', 'kubectl get nodes -l node-role.kubernetes.io/control-plane', 'kubectl get all -A -o yaml | grep -n "node-role.kubernetes.io/master"'],
      labs: ['s79-kubeadm-upgrade', 's235-half-finished-upgrade', 's177-cni-missing', 's185-labels-at-scale', 's63-etcd-backup'],
      src: { t: 'Reddit Engineering: You Broke Reddit, the Pi-Day outage', u: 'https://www.reddit.com/r/RedditEng/comments/11xx5o0/you_broke_reddit_the_piday_outage/' }
    },
    {
      id: 'openai-control-plane-2024', cat: 'k8s', org: 'OpenAI', date: '2024-12-11', title: 'A new telemetry service overloaded the API servers',
      what: 'For roughly four hours, OpenAI services were degraded or unavailable. The trigger was a monitoring change, not a code release of the product itself.',
      chain: [
        'A newly deployed telemetry service made a very large number of Kubernetes API requests on big clusters.',
        'The API servers became overloaded and the control plane stopped answering reliably.',
        'DNS-based service discovery depends on the control plane, so even healthy workloads could not find each other. The change had looked fine on smaller staging clusters.'
      ],
      lessons: [
        'A "read-only" agent can still take down the API server if it lists or watches everything on every node.',
        'Staging must look like production in size, or load problems only show up in production.',
        'Keep data-plane features (DNS, traffic) from needing the control plane at request time, and keep a way to reach the control plane when it is struggling.'
      ],
      check: ['kubectl get --raw /readyz?verbose', 'kubectl get --raw /metrics | grep apiserver_current_inflight_requests', 'kubectl -n kube-system get pods -l k8s-app=kube-dns'],
      labs: ['s82-coredns-down', 's117-corefile', 's175-apiserver-etcd', 's211-ndots-dnsconfig'],
      src: { t: 'OpenAI status: incident report for 11 December 2024', u: 'https://status.openai.com/incidents/ctrsv3lwd797' }
    },
    {
      id: 'datadog-networkd-2023', cat: 'k8s', org: 'Datadog', date: '2023-03-08', title: 'An OS security update erased the pod routes',
      what: 'A multi-region outage hit Datadog across five regions when nodes lost their network routes after an automatic operating-system update.',
      chain: [
        'A systemd security update was applied automatically through a legacy update channel that was meant to be off.',
        'The update restarted `systemd-networkd`, which removed routes that the Cilium CNI had added itself.',
        'Nodes lost pod connectivity and many became unusable at the same moment, so the failure was fleet-wide rather than one machine.'
      ],
      lessons: [
        'Unattended OS updates on nodes are a change to production. Control when and how they happen, and stagger them.',
        'The node network is shared between the OS and the CNI; tell the OS not to manage routes it does not own.',
        'Roll changes out in waves with a health check between waves, even for "just a security patch".'
      ],
      check: ['kubectl get nodes', 'kubectl describe node <node> | grep -A8 Conditions', 'kubectl -n kube-system get pods -o wide | grep -i cilium\\|calico\\|flannel'],
      labs: ['s70-kubelet-down', 's177-cni-missing', 's17-drain-cordon', 's80-node-replace'],
      src: { t: 'Datadog engineering: the 8 March 2023 multi-region incident', u: 'https://www.datadoghq.com/blog/engineering/2023-03-08-multiregion-infrastructure-connectivity-issue/' }
    },
    {
      id: 'tesla-open-console-2018', cat: 'security', org: 'Tesla', date: '2018-02-20', title: 'An admin console with no password',
      what: 'Researchers found a Kubernetes administration console at Tesla that required no password. Attackers had already used the access to run cryptocurrency mining.',
      chain: [
        'The management console was reachable from the internet and had no authentication in front of it.',
        'Through it, credentials for the company\'s cloud account were exposed, which opened the way to resources outside the cluster.',
        'The attackers used the access to run cryptocurrency mining on the company\'s cloud bill.'
      ],
      lessons: [
        'Never expose a dashboard or API without authentication, and prefer not to expose it at all.',
        'Treat anything a pod can read (environment, mounted tokens, instance metadata) as reachable by an attacker who gets into that pod.',
        'Watch for unexplained CPU use and for unusual egress, and audit who can create pods.'
      ],
      check: ['kubectl get svc -A | grep -i "LoadBalancer\\|NodePort"', 'kubectl get clusterrolebinding -o wide | grep -i "default\\|anonymous"', 'kubectl auth can-i --list --as=system:anonymous'],
      labs: ['s78-default-sa-admin', 's113-open-binding', 's190-kubelet-hardening', 's74-privileged-hunt', 's112-audit-hunt'],
      src: { t: 'TechCrunch: Tesla cloud account used to mine cryptocurrency (RedLock research)', u: 'https://techcrunch.com/2018/02/20/poor-cloud-security-let-hackers-mine-cryptocurrency-on-teslas-dime/' }
    },
    {
      id: 'ingressnightmare-2025', cat: 'security', org: 'ingress-nginx', date: '2025-03-24', title: 'IngressNightmare: the admission webhook as a way in',
      what: 'Researchers disclosed a set of vulnerabilities in the ingress-nginx admission controller, including CVE-2025-1974 (critical, CVSS 9.8), that could let an attacker run code in the controller pod.',
      chain: [
        'The admission controller is a webhook that validates Ingress objects. It was reachable from other pods on the network, not only from the API server.',
        'A crafted request could make the validation step load attacker-controlled configuration.',
        'By default the controller can read Secrets cluster-wide, so running code in it can expose the whole cluster.'
      ],
      lessons: [
        'Upgrade to a patched release. If you cannot yet, allow only the API server to reach the webhook, or turn the admission controller off.',
        'Run network policies that default to deny, so one pod cannot freely call another namespace\'s webhooks.',
        'Give controllers the least RBAC they need; broad Secret access turns a controller bug into a cluster bug.'
      ],
      check: ['kubectl get validatingwebhookconfigurations', 'kubectl -n ingress-nginx get deploy -o jsonpath=\'{.items[*].spec.template.spec.containers[*].image}\'', 'kubectl get networkpolicy -A'],
      labs: ['s12-netpol-isolate', 's52-netpol-namespace', 's72-dead-webhook', 's158-vap-binding', 's75-rbac-least-privilege'],
      src: { t: 'Wiz Research: IngressNightmare, the ingress-nginx vulnerabilities', u: 'https://www.wiz.io/blog/ingress-nginx-kubernetes-vulnerabilities' }
    },
    {
      id: 'runc-cve-2019-5736', cat: 'containers', org: 'runc / Docker', date: '2019-02-11', title: 'A container that overwrote the host\'s runc',
      what: 'CVE-2019-5736 let a malicious container replace the runc binary on its host and so gain root on the node.',
      chain: [
        'runc is the low-level tool that starts containers; it runs as root on the host.',
        'A process inside the container could reach runc through `/proc/self/exe` while it was starting and write to it.',
        'The next time runc ran, it executed the attacker\'s code as host root.'
      ],
      lessons: [
        'A container is a process on a shared kernel, not a virtual machine. Keep the runtime and the kernel patched.',
        'Reduce what a compromised container can do: non-root, read-only root filesystem, dropped capabilities, seccomp, user namespaces.',
        'Only run images you trust, and use a sandboxed runtime class for code you do not.'
      ],
      check: ['kubectl get nodes -o wide', 'kubectl get pods -A -o jsonpath=\'{range .items[*]}{.metadata.namespace}/{.metadata.name}{" "}{.spec.securityContext.runAsNonRoot}{"\\n"}{end}\'', 'kubectl get runtimeclass'],
      labs: ['s77-hardened-pod', 's109-seccomp-default', 's124-runtimeclass', 's166-user-namespace', 's205-readonly-rootfs', 's53-psa-baseline'],
      src: { t: 'oss-security announcement of CVE-2019-5736', u: 'https://www.openwall.com/lists/oss-security/2019/02/11/2' }
    },
    {
      id: 'docker-hub-pull-limits', cat: 'containers', org: 'Docker Hub', date: '2020-11-02', title: 'Rate limits on image pulls broke deployments',
      what: 'When Docker Hub began to limit anonymous and free pulls, clusters that pulled public images straight from it started failing with `toomanyrequests`.',
      chain: [
        'Many nodes share one outbound IP address, so a whole cluster counted as one anonymous user.',
        'A rollout or a node replacement pulls many images at once and hits the limit.',
        'Pods then sit in ErrImagePull and ImagePullBackOff while the registry refuses new pulls.'
      ],
      lessons: [
        'Do not depend on a public registry for production. Mirror the images you need into a registry you control.',
        'Authenticate pulls with an image pull secret, and pin images by digest so that a mirror holds exactly what you tested.',
        'Limits and plans change over time: read the current registry documentation instead of trusting remembered numbers.'
      ],
      check: ['kubectl get events -A --field-selector reason=Failed | grep -i toomanyrequests', 'kubectl get pods -A | grep -i "ImagePull\\|ErrImage"', 'kubectl get sa default -o yaml | grep -A2 imagePullSecrets'],
      labs: ['s02-imagepull', 's55-image-pull-secret', 's192-registry-policy', 's41-job-bad-image'],
      src: { t: 'Docker documentation: Docker Hub usage and pull limits', u: 'https://docs.docker.com/docker-hub/usage/pulls/' }
    }
  ];
})(typeof window !== 'undefined' ? window : globalThis);
