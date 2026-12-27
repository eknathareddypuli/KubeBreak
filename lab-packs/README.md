# KubeBreak lab packs (real cluster)

Every interactive lab in the browser is also exported here as plain bash + kubectl, generated from the same lab specs, so you can run it on a **real** cluster (kind, minikube, k3d, a homelab).

```bash
cd lab-packs
./kubebreak.sh cluster          # optional: needs Docker + kind
./kubebreak.sh setup s02-imagepull
# ...fix it with kubectl...
./kubebreak.sh check s02-imagepull
./kubebreak.sh reset s02-imagepull
```

Notes
- Scripts use your **current kubectl context** — never run them against a production cluster. They create and delete the lab namespaces.
- Labs that mention `worker1`/`worker2` (drain/cordon/label) need those node names: on kind they are `kubebreak-worker`/`kubebreak-worker2` — substitute them.
- Check scripts assert the same end state as the in-browser Check button. Real clusters converge slower: re-run `check.sh` after a few seconds.
- These packs are generated, and have been syntax-checked (`bash -n`) but **not every lab has been run end-to-end against a real cluster** — please open an issue if one misbehaves.

## Labs (290)

| Lab | Level | Tracks | Time |
|---|---|---|---|
| [S01 Prod is down: pods stuck in Pending](s01-pending-cpu/README.md) | Beginner | CKA | 10 min |
| [S02 Prod is down: ImagePullBackOff](s02-imagepull/README.md) | Beginner | CKA, CKAD | 8 min |
| [S03 CrashLoopBackOff: OOMKilled](s03-oomkilled/README.md) | Beginner | CKA | 12 min |
| [S04 Service has no endpoints](s04-no-endpoints/README.md) | Beginner | CKA, CKAD | 10 min |
| [S05 CreateContainerConfigError: missing ConfigMap](s05-config-error/README.md) | Beginner | CKAD | 10 min |
| [S06 Bad rollout: undo, scale, then upgrade](s06-rollout-rollback/README.md) | Beginner | CKAD, CKA | 15 min |
| [S07 Taints, tolerations and nodeSelector](s07-scheduling/README.md) | Beginner | CKA | 15 min |
| [S08 Liveness and readiness probes](s08-probes/README.md) | Beginner | CKAD | 15 min |
| [S09 Jobs and CronJobs](s09-jobs/README.md) | Beginner | CKAD | 12 min |
| [S10 Multi-container pod: log sidecar](s10-sidecar/README.md) | Beginner | CKAD | 15 min |
| [S11 RBAC: least-privilege deployer](s11-rbac-sa/README.md) | Intermediate | CKA, CKS | 15 min |
| [S12 NetworkPolicy: lock down the database](s12-netpol-isolate/README.md) | Intermediate | CKA, CKS | 15 min |
| [S13 PVC stuck Pending](s13-pvc-pending/README.md) | Intermediate | CKA | 12 min |
| [S14 StatefulSet: scale with stable storage](s14-statefulset-pvc/README.md) | Intermediate | CKA, CKAD | 12 min |
| [S15 ResourceQuota blocks the rollout](s15-quota-limits/README.md) | Intermediate | CKA | 12 min |
| [S16 Autoscale a Deployment with HPA](s16-hpa/README.md) | Intermediate | CKA, CKAD | 10 min |
| [S17 Node maintenance: cordon and drain](s17-drain-cordon/README.md) | Intermediate | CKA | 10 min |
| [S18 CreateContainerConfigError: missing Secret](s18-secret-env/README.md) | Intermediate | CKAD | 10 min |
| [S19 Ingress: host + path routing](s19-ingress/README.md) | Intermediate | CKA, CKAD | 15 min |
| [S20 High availability: PDB + topology spread](s20-pdb-spread/README.md) | Intermediate | CKA | 15 min |
| [S21 Pod Security Admission: restricted namespace](s21-psa-restricted/README.md) | Advanced | CKS | 20 min |
| [S22 Harden ServiceAccount token mounting](s22-sa-token/README.md) | Advanced | CKS | 15 min |
| [S23 Gateway API: Gateway + HTTPRoute](s23-gateway-api/README.md) | Advanced | CKA | 15 min |
| [S24 Extend Kubernetes: CRD + custom resource](s24-crd/README.md) | Advanced | CKA, CKAD | 15 min |
| [S25 Kustomize: base + prod overlay](s25-kustomize/README.md) | Advanced | CKAD | 15 min |
| [S26 Onboard a tenant namespace](s26-multitenant/README.md) | Advanced | CKA, CKS | 20 min |
| [S27 Scan images and replace the vulnerable ones](s27-image-scan/README.md) | Advanced | CKS | 15 min |
| [S28 Incident: three faults, one outage](s28-incident/README.md) | Expert | CKA, CKAD | 30 min |
| [S29 Service reachable but requests fail: wrong targetPort](s29-svc-targetport/README.md) | Intermediate | CKA, CKAD | 12 min |
| [S30 Deployed into the wrong namespace](s30-wrong-namespace/README.md) | Beginner | CKA, CKAD | 8 min |
| [S31 Init:CrashLoopBackOff — failing init container](s31-init-container/README.md) | Intermediate | CKAD | 12 min |
| [S32 Missing ConfigMap key breaks the pod](s32-cm-env-missing/README.md) | Beginner | CKAD | 10 min |
| [S33 Mount a ConfigMap as a file](s33-cm-volume/README.md) | Intermediate | CKAD | 12 min |
| [S34 Pending: nodeSelector matches no node](s34-nodeselector/README.md) | Beginner | CKA, CKAD | 8 min |
| [S35 Every node is tainted — add a toleration](s35-taint-toleration/README.md) | Intermediate | CKA | 12 min |
| [S36 Required node affinity with no matching node](s36-node-affinity/README.md) | Intermediate | CKA, CKAD | 12 min |
| [S37 Spread replicas with pod anti-affinity](s37-pod-antiaffinity/README.md) | Intermediate | CKA, CKAD | 15 min |
| [S38 Insufficient memory](s38-memory-too-high/README.md) | Beginner | CKA | 8 min |
| [S39 Roll back to a specific revision](s39-rollout-revision/README.md) | Intermediate | CKAD | 12 min |
| [S40 CronJob never runs: suspended + wrong schedule](s40-cronjob-fix/README.md) | Intermediate | CKAD | 12 min |
| [S41 Job stuck: ImagePullBackOff](s41-job-bad-image/README.md) | Intermediate | CKAD | 10 min |
| [S42 DaemonSet only runs on one node](s42-daemonset-all-nodes/README.md) | Intermediate | CKA | 10 min |
| [S43 StatefulSet needs a headless Service](s43-headless-service/README.md) | Intermediate | CKA, CKAD | 10 min |
| [S44 Bind a PVC to a pre-created PersistentVolume](s44-static-pv/README.md) | Advanced | CKA | 15 min |
| [S45 HPA points at the wrong Deployment](s45-hpa-wrong-target/README.md) | Intermediate | CKA, CKAD | 10 min |
| [S46 PodDisruptionBudget blocks a node drain](s46-pdb-blocks-drain/README.md) | Advanced | CKA | 15 min |
| [S47 LimitRange rejects the pod](s47-limitrange-max/README.md) | Intermediate | CKA | 12 min |
| [S48 Pod-count quota blocks scaling](s48-quota-pods/README.md) | Beginner | CKA | 8 min |
| [S49 ClusterRole: let a ServiceAccount list nodes](s49-clusterrole-nodes/README.md) | Intermediate | CKA, CKS | 12 min |
| [S50 RoleBinding points at the wrong Role](s50-rolebinding-wrong-role/README.md) | Intermediate | CKA, CKS | 12 min |
| [S51 NetworkPolicy egress: allow only the API](s51-netpol-egress/README.md) | Advanced | CKS, CKA | 15 min |
| [S52 NetworkPolicy: allow only a labelled namespace](s52-netpol-namespace/README.md) | Advanced | CKS, CKA | 15 min |
| [S53 Pod Security (baseline) rejects a privileged pod](s53-psa-baseline/README.md) | Intermediate | CKS | 12 min |
| [S54 hostPath volume blocked by Pod Security](s54-hostpath-baseline/README.md) | Intermediate | CKS | 12 min |
| [S55 ImagePullBackOff from a private registry](s55-image-pull-secret/README.md) | Intermediate | CKAD, CKA | 12 min |
| [S56 Rotate a Secret and restart the workload](s56-rollout-restart-secret/README.md) | Beginner | CKAD | 10 min |
| [S57 Ingress with TLS termination](s57-ingress-tls/README.md) | Intermediate | CKA, CKAD | 15 min |
| [S58 Expose a Service on a fixed NodePort](s58-nodeport-fixed/README.md) | Beginner | CKA, CKAD | 10 min |
| [S59 ExternalName Service for an outside database](s59-externalname/README.md) | Intermediate | CKA, CKAD | 10 min |
| [S60 Canary release: 20% of traffic via replica ratio](s60-canary-weights/README.md) | Intermediate | CKAD | 12 min |
| [S61 Blue/green switch by Service selector](s61-blue-green/README.md) | Intermediate | CKAD | 12 min |
| [S62 Kustomize: override the image tag](s62-kustomize-images/README.md) | Intermediate | CKAD | 12 min |
| [S63 Back up etcd with a snapshot](s63-etcd-backup/README.md) | Advanced | CKA | 10 min |
| [S64 JSONPath: extract node names and images](s64-jsonpath-nodes/README.md) | Intermediate | CKA, CKAD | 10 min |
| [S65 custom-columns and --sort-by](s65-custom-columns/README.md) | Intermediate | CKA, CKAD | 10 min |
| [S66 Imperative speed run (CKAD style)](s66-imperative-speedrun/README.md) | Beginner | CKAD, CKA | 8 min |
| [S67 Find the pod that keeps restarting](s67-find-restarts/README.md) | Intermediate | CKA, CKAD | 10 min |
| [S68 Clean up temporary namespaces by label](s68-multi-ns-cleanup/README.md) | Beginner | CKA | 8 min |
| [S69 Namespace stuck in Terminating](s69-stuck-terminating/README.md) | Intermediate | CKA, CKAD | 10 min |
| [S70 Node NotReady: kubelet stopped](s70-kubelet-down/README.md) ⚠ partly simulator-based | Intermediate | CKA | 10 min |
| [S71 Kubelet crash-loops after a reboot](s71-kubelet-swap/README.md) ⚠ partly simulator-based | Advanced | CKA | 12 min |
| [S72 Pods will not create: dead admission webhook](s72-dead-webhook/README.md) | Advanced | CKA, CKAD | 12 min |
| [S73 kubectl: certificate has expired](s73-expired-certs/README.md) ⚠ partly simulator-based | Advanced | CKA | 12 min |
| [S74 Hunt the privileged workloads](s74-privileged-hunt/README.md) | Advanced | CKS | 12 min |
| [S75 Cut a wildcard Role down to least privilege](s75-rbac-least-privilege/README.md) | Advanced | CKS, CKA | 10 min |
| [S76 Pin and vet container images](s76-image-hygiene/README.md) | Intermediate | CKS | 10 min |
| [S77 Harden a pod's securityContext](s77-hardened-pod/README.md) | Advanced | CKS, CKAD | 12 min |
| [S78 The default ServiceAccount is cluster-admin](s78-default-sa-admin/README.md) | Advanced | CKS, CKA | 10 min |
| [S79 Upgrade the cluster one minor version (kubeadm)](s79-kubeadm-upgrade/README.md) ⚠ partly simulator-based | Advanced | CKA | 18 min |
| [S80 Replace a dead node (drain, delete, reset, rejoin)](s80-node-replace/README.md) ⚠ partly simulator-based | Advanced | CKA | 15 min |
| [S81 Node under disk pressure: pods being evicted](s81-disk-pressure/README.md) ⚠ partly simulator-based | Intermediate | CKA | 10 min |
| [S82 Nothing resolves: CoreDNS scaled to zero](s82-coredns-down/README.md) | Intermediate | CKA | 8 min |
| [S83 LoadBalancer stuck on <pending>](s83-lb-pending/README.md) | Intermediate | CKA, CKAD | 8 min |
| [S84 Service unreachable: climb the ladder](s84-service-ladder/README.md) | Advanced | CKA, CKAD | 15 min |
| [S85 Critical pods Pending: priority and preemption](s85-priority-preemption/README.md) | Advanced | CKA | 12 min |
| [S86 Memory pressure: who gets evicted first?](s86-qos-eviction/README.md) ⚠ partly simulator-based | Advanced | CKA | 12 min |
| [S87 Right-size requests from VPA-style recommendations](s87-rightsizing/README.md) | Intermediate | CKA, CKAD | 10 min |
| [S88 HPA wants 6 replicas, the quota allows 4](s88-hpa-vs-quota/README.md) | Advanced | CKA, CKAD | 10 min |
| [S89 Set up kubeconfig contexts for two environments](s89-context-namespace/README.md) | Beginner | CKA, CKAD | 8 min |
| [S90 Delete the staging job — not the production one](s90-wrong-context/README.md) | Intermediate | CKA, CKAD | 8 min |
| [S91 Incident: Black Friday checkout](s91-black-friday/README.md) | Advanced | CKA, CKAD | 20 min |
| [S92 Incident: the silent database](s92-silent-database/README.md) | Advanced | CKA, CKAD | 20 min |
| [S93 Incident: the release that never finishes](s93-release-gone-wrong/README.md) | Advanced | CKAD, CKA | 18 min |
| [S94 Incident: capacity crunch](s94-capacity-crunch/README.md) | Advanced | CKA | 18 min |
| [S95 Incident: the Pi-Day replay](s95-pi-day-replay/README.md) ⚠ partly simulator-based | Expert | CKA | 25 min |
| [S96 Incident: two workers down at once](s96-two-nodes-down/README.md) ⚠ partly simulator-based | Expert | CKA | 22 min |
| [S97 Storage: keep the data, allow expansion](s97-pv-retain/README.md) | Intermediate | CKA | 12 min |
| [S98 Drain a node that holds a bare pod](s98-drain-bare-pod/README.md) | Advanced | CKA | 12 min |
| [S99 NoExecute taint: evict, but spare the critical pod](s99-noexecute-eviction/README.md) | Advanced | CKA | 14 min |
| [S100 HPA shows <unknown>: no CPU requests](s100-hpa-unknown/README.md) | Intermediate | CKA, CKAD | 12 min |
| [S101 RBAC: one ClusterRole, bound per namespace](s101-clusterrole-reuse/README.md) | Intermediate | CKA, CKS | 12 min |
| [S102 Gateway API: the route attaches to nothing](s102-httproute-fix/README.md) | Advanced | CKA | 14 min |
| [S103 Job: completions, parallelism and a deadline](s103-job-parallel/README.md) | Intermediate | CKAD | 12 min |
| [S104 CronJob: no overlap, tidy history](s104-cronjob-policy/README.md) | Intermediate | CKAD | 10 min |
| [S105 Slow starter: add a startup probe](s105-startup-probe/README.md) | Advanced | CKAD | 12 min |
| [S106 Inject config: envFrom and a read-only Secret volume](s106-config-injection/README.md) | Intermediate | CKAD | 14 min |
| [S107 Rollout strategy: never lose capacity](s107-rolling-strategy/README.md) | Intermediate | CKAD | 10 min |
| [S108 Fix a manifest that uses a removed API version](s108-old-apiversion/README.md) | Intermediate | CKAD | 10 min |
| [S109 System hardening: seccomp RuntimeDefault](s109-seccomp-default/README.md) | Advanced | CKS | 12 min |
| [S110 Default-deny, then allow only what is needed](s110-default-deny/README.md) | Advanced | CKS, CKA | 16 min |
| [S111 Stop leaking secrets through env vars](s111-secret-volume/README.md) | Intermediate | CKS, CKAD | 12 min |
| [S112 Read the audit log: who touched the secret?](s112-audit-hunt/README.md) | Advanced | CKS | 14 min |
| [S113 Hardening: an over-broad binding and the default ServiceAccount](s113-open-binding/README.md) | Advanced | CKS | 14 min |
| [S114 Pod Security: warn and audit before you enforce](s114-psa-rollout/README.md) | Advanced | CKS | 12 min |
| [S115 Restore etcd from the right snapshot](s115-etcd-restore/README.md) | Advanced | CKA | 15 min |
| [S116 Static pods: fix it in the manifest, not with kubectl](s116-static-pod/README.md) | Intermediate | CKA | 10 min |
| [S117 DNS is up but Service names do not resolve: the Corefile](s117-corefile/README.md) | Intermediate | CKA | 12 min |
| [S118 StatefulSet scale-down: what happens to the volumes?](s118-sts-scale-down/README.md) | Intermediate | CKA | 12 min |
| [S119 Quota and LimitRange: who spent the CPU?](s119-quota-limitrange/README.md) | Intermediate | CKA | 12 min |
| [S120 Ambassador pattern: talk to localhost, let a proxy do the rest](s120-ambassador/README.md) | Intermediate | CKAD | 12 min |
| [S121 Change config without a restart: volume vs env](s121-config-reload/README.md) | Intermediate | CKAD | 12 min |
| [S122 A failing Job: stop the retries, fix, and tidy up](s122-job-backoff/README.md) | Intermediate | CKAD | 10 min |
| [S123 Helm: roll back a bad upgrade, then upgrade safely](s123-helm-rollback/README.md) ⚠ partly simulator-based | Intermediate | CKAD | 15 min |
| [S124 Run untrusted code in a sandbox: RuntimeClass](s124-runtimeclass/README.md) | Advanced | CKS | 10 min |
| [S125 Encrypt Secrets at rest in etcd](s125-encryption-at-rest/README.md) | Advanced | CKS | 15 min |
| [S126 Runtime alert: who spawned a shell in production?](s126-runtime-alert/README.md) | Advanced | CKS | 12 min |
| [S127 Fix the failed API-server checks from a CIS scan](s127-apiserver-bench/README.md) | Advanced | CKS | 12 min |
| [S128 Review a manifest: fix six production anti-patterns](s128-manifest-review/README.md) | Intermediate | CKAD | 15 min |
| [S129 Zero-downtime rollout: surge, readiness, preStop, PDB](s129-zero-downtime/README.md) | Advanced | CKA, CKAD | 15 min |
| [S130 Onboard a developer: client certificate, RBAC, kubeconfig](s130-cert-user/README.md) | Advanced | CKA, CKS | 20 min |
| [S131 Pending CSRs: approve one, deny the dangerous one](s131-review-csrs/README.md) | Advanced | CKS | 12 min |
| [S132 A developer laptop was stolen: remove what the certificate can do](s132-leaked-cert/README.md) | Advanced | CKS | 15 min |
| [S133 PriorityClass: a missing class and a batch job that evicts](s133-priorityclass-policy/README.md) | Advanced | CKA | 15 min |
| [S134 Three tickets, three contexts: switch first, then act](s134-context-tickets/README.md) | Intermediate | CKA, CKAD | 12 min |
| [S135 Auditors cannot read pods: bind the group the certificate carries](s135-cert-group-rbac/README.md) | Advanced | CKS | 12 min |
| [S136 INCIDENT: checkout is down (four faults, one symptom)](s136-incident-checkout/README.md) | Advanced | CKA, CKAD | 20 min |
| [S137 INCIDENT: render workers will not run (leave the sick node alone)](s137-incident-render/README.md) | Advanced | CKA | 20 min |
| [S138 INCIDENT: release 42 broke `api` and `worker`](s138-incident-release/README.md) | Advanced | CKAD | 20 min |
| [S139 INCIDENT: frontend cannot reach backend (three layers)](s139-incident-backend/README.md) | Advanced | CKA, CKS | 20 min |
| [S140 Worked example: ImagePullBackOff (watch, then do)](s140-worked-imagepull/README.md) | Beginner | CKA, CKAD | 10 min |
| [S141 Worked example: Service with no endpoints (watch, then do)](s141-worked-selector/README.md) | Beginner | CKA, CKAD | 10 min |
| [S142 Worked example: missing ConfigMap (watch, then do)](s142-worked-configmap/README.md) | Beginner | CKAD | 10 min |
| [S143 YAML repair: the tab character](s143-yaml-tab/README.md) | Beginner | CKA, CKAD | 10 min |
| [S144 YAML repair: wrong indentation](s144-yaml-indent/README.md) | Beginner | CKA, CKAD | 10 min |
| [S145 YAML repair: removed apiVersion](s145-yaml-apiversion/README.md) | Beginner | CKA, CKAD | 10 min |
| [S146 YAML repair: selector that matches nothing](s146-yaml-selector/README.md) | Intermediate | CKA, CKAD | 10 min |
| [S147 Gateway API: header routing and a 90/10 split](s147-gateway-canary/README.md) | Intermediate | CKA | 12 min |
| [S148 Gateway API: cross-namespace backend needs a ReferenceGrant](s148-gateway-referencegrant/README.md) | Intermediate | CKA | 12 min |
| [S149 CRD: the custom resource is rejected by its schema](s149-crd-schema/README.md) | Intermediate | CKA, CKAD | 12 min |
| [S150 Helm: install with a values file, then upgrade without losing it](s150-helm-values/README.md) | Intermediate | CKAD, CKA | 12 min |
| [S151 Write the audit policy: log secret access, but never its content](s151-audit-policy/README.md) | Advanced | CKS | 15 min |
| [S152 AppArmor: write a profile and attach it with the current field](s152-apparmor/README.md) | Advanced | CKS | 15 min |
| [S153 Falco: fix a noisy, uninformative shell rule](s153-falco-rule/README.md) | Advanced | CKS | 12 min |
| [S154 Read a Trivy report: what must be fixed first](s154-trivy-report/README.md) | Intermediate | CKS | 10 min |
| [S155 Version skew: which components are out of policy?](s155-version-skew/README.md) | Intermediate | CKA | 10 min |
| [S156 Debug a shell-less pod with an ephemeral container](s156-ephemeral-debug/README.md) | Intermediate | CKA, CKAD | 8 min |
| [S157 Debug a crashing pod with a copy, then fix the real cause](s157-debug-copy/README.md) | Advanced | CKA, CKAD | 15 min |
| [S158 An admission policy that does nothing: add the binding](s158-vap-binding/README.md) | Advanced | CKA, CKS | 12 min |
| [S159 Your deployment is rejected by an admission policy](s159-vap-rejected/README.md) | Intermediate | CKAD | 10 min |
| [S160 Grow a bound PVC without losing data](s160-pvc-expand/README.md) | Intermediate | CKA | 10 min |
| [S161 Change the setting in an immutable ConfigMap](s161-immutable-config/README.md) | Intermediate | CKAD | 10 min |
| [S162 One directory from a ConfigMap, a Secret and the Downward API](s162-projected-volume/README.md) | Intermediate | CKAD | 12 min |
| [S163 Make the log shipper a native sidecar](s163-native-sidecar/README.md) | Intermediate | CKAD | 10 min |
| [S164 NetworkPolicy: ipBlock and a port range](s164-netpol-iprange/README.md) | Advanced | CKS, CKA | 15 min |
| [S165 Resize a running pod without restarting it](s165-inplace-resize/README.md) | Advanced | CKA, CKAD | 10 min |
| [S166 Map root in the container to a harmless host user](s166-user-namespace/README.md) | Intermediate | CKS | 8 min |
| [S167 Documentation lookup: find the field in kubectl explain](s167-explain-lookup/README.md) | Beginner | CKA, CKAD, CKS | 10 min |
| [S168 Documentation lookup: what is required, and what is allowed](s168-explain-required/README.md) | Intermediate | CKA, CKAD | 12 min |
| [S169 Documentation lookup: build the object from explain, not from memory](s169-build-from-explain/README.md) | Advanced | CKAD, CKA | 15 min |
| [S170 CAPSTONE (CKA): the half-built platform](s170-capstone-cka/README.md) | Advanced | CKA | 45 min |
| [S171 CAPSTONE (CKAD): ship the orders service](s171-capstone-ckad/README.md) | Advanced | CKAD | 45 min |
| [S172 CAPSTONE (CKS): harden the payments namespace](s172-capstone-cks/README.md) | Advanced | CKS | 45 min |
| [S173 New pods stay Pending and there are no events at all](s173-scheduler-down/README.md) | Advanced | CKA | 12 min |
| [S174 A Deployment creates no ReplicaSet](s174-controller-manager/README.md) | Advanced | CKA | 12 min |
| [S175 kubectl says connection refused: the API server is down](s175-apiserver-etcd/README.md) | Advanced | CKA | 15 min |
| [S176 kube-proxy crash-loops after a config change](s176-kube-proxy-mode/README.md) | Intermediate | CKA | 12 min |
| [S177 Every new pod is stuck in ContainerCreating](s177-cni-missing/README.md) | Advanced | CKA | 12 min |
| [S178 The node will not join: the saved join command is a day old](s178-join-token-expired/README.md) ⚠ partly simulator-based | Intermediate | CKA | 12 min |
| [S179 `kubectl top` says "Metrics API not available"](s179-metrics-server/README.md) | Intermediate | CKA, CKAD | 10 min |
| [S180 A PVC without a class stays Pending: no default StorageClass](s180-no-default-sc/README.md) | Intermediate | CKA | 10 min |
| [S181 Writes fail with "database space exceeded"](s181-etcd-nospace/README.md) ⚠ partly simulator-based | Advanced | CKA | 15 min |
| [S182 Two containers in one pod: which one is crashing?](s182-multi-logs/README.md) | Intermediate | CKAD, CKA | 12 min |
| [S183 Five warnings in the namespace: find the one that matters](s183-events-triage/README.md) | Intermediate | CKAD, CKA | 12 min |
| [S184 Manifests from the old cluster: removed API versions](s184-removed-apis/README.md) | Intermediate | CKAD, CKA | 15 min |
| [S185 Label, annotate and select at scale](s185-labels-at-scale/README.md) | Beginner | CKAD, CKA | 10 min |
| [S186 Service targetPort by name: no endpoints](s186-named-port/README.md) | Intermediate | CKAD, CKA | 10 min |
| [S187 Adapter pattern: expose legacy logs to a collector](s187-adapter-sidecar/README.md) | Intermediate | CKAD | 15 min |
| [S188 Kustomize: a prod overlay with a patch and a generated ConfigMap](s188-kustomize-overlay/README.md) | Intermediate | CKAD | 15 min |
| [S189 Helm upgrade without losing the values you set](s189-helm-reuse-values/README.md) | Intermediate | CKAD | 12 min |
| [S190 Harden the kubelet: no anonymous access, no AlwaysAllow, no read-only port](s190-kubelet-hardening/README.md) | Advanced | CKS | 12 min |
| [S191 kube-bench FAILs: fix file permissions and ownership](s191-bench-permissions/README.md) ⚠ partly simulator-based | Intermediate | CKS | 12 min |
| [S192 Only images from the internal registry: a ValidatingAdmissionPolicy](s192-registry-policy/README.md) | Advanced | CKS | 15 min |
| [S193 A pod with a Localhost seccomp profile will not start](s193-seccomp-localhost/README.md) | Advanced | CKS | 12 min |
| [S194 AppArmor profile named in the pod but not loaded on the node](s194-apparmor-load/README.md) ⚠ partly simulator-based | Advanced | CKS | 12 min |
| [S195 Falco: alert when a container reads /etc/shadow](s195-falco-shadow/README.md) | Advanced | CKS | 12 min |
| [S196 Falco: alert on unexpected outbound connections from containers](s196-falco-outbound/README.md) | Advanced | CKS | 12 min |
| [S197 A password was committed in a ConfigMap](s197-secret-in-configmap/README.md) | Intermediate | CKS, CKAD | 15 min |
| [S198 Topology spread: three pods stay Pending with free nodes](s198-topology-spread/README.md) | Advanced | CKA | 15 min |
| [S199 Volume node affinity conflict: the disk is on a different node](s199-pv-node-affinity/README.md) | Advanced | CKA | 15 min |
| [S200 hostPort: only two of four replicas can ever run](s200-hostport-conflict/README.md) | Intermediate | CKA, CKAD | 12 min |
| [S201 kubectl apply is refused: requests above limits](s201-requests-above-limits/README.md) | Beginner | CKAD | 8 min |
| [S202 ErrImageNeverPull: the image is not on the node](s202-pull-policy-never/README.md) | Beginner | CKAD | 8 min |
| [S203 Downward API: pass the node name and pod IP to the container](s203-downward-api/README.md) | Intermediate | CKAD | 10 min |
| [S204 The Job exists but never runs: suspended](s204-job-suspended/README.md) | Beginner | CKAD | 8 min |
| [S205 Read-only root filesystem: nginx crashes at start](s205-readonly-rootfs/README.md) | Intermediate | CKS, CKAD | 15 min |
| [S206 apply fails: the Deployment selector is immutable](s206-immutable-selector/README.md) | Intermediate | CKAD, CKA | 12 min |
| [S207 A bare Pod refuses the new CPU limit](s207-pod-immutable/README.md) | Beginner | CKAD | 8 min |
| [S208 StatefulSet: one broken pod blocks the other two](s208-sts-parallel/README.md) | Advanced | CKA | 15 min |
| [S209 Service: keep client IPs and sticky sessions](s209-svc-traffic-policy/README.md) | Intermediate | CKA, CKAD | 12 min |
| [S210 Digest pinning: one image reference is malformed](s210-image-digest/README.md) | Intermediate | CKS, CKAD | 12 min |
| [S211 DNS: every external lookup tries five search domains first](s211-ndots-dnsconfig/README.md) | Advanced | CKA | 15 min |
| [S212 RBAC: a team lead may create bindings, but only for one role](s212-rbac-bind/README.md) ⚠ partly simulator-based | Advanced | CKA, CKS | 15 min |
| [S213 StatefulSet canary: update only the last pod](s213-sts-canary/README.md) | Advanced | CKA | 15 min |
| [S214 StatefulSet rollout "complete" but three pods are still on the old image](s214-sts-finish-rollout/README.md) | Advanced | CKA | 12 min |
| [S215 Only the admin certificate expired: renew it and refresh the kubeconfig](s215-admin-cert-renew/README.md) ⚠ partly simulator-based | Advanced | CKA | 15 min |
| [S216 Game day: three independent faults in one namespace](s216-gameday-three/README.md) | Advanced | CKA, CKAD | 25 min |
| [S217 NetworkPolicy: two selectors in one peer, not two peers](s217-netpol-and-or/README.md) | Advanced | CKA, CKAD, CKS | 15 min |
| [S218 Deployment has no pods: its ServiceAccount does not exist](s218-missing-sa-view/README.md) | Intermediate | CKAD, CKA | 12 min |
| [S219 Pod refuses to start: runAsNonRoot with an image that runs as root](s219-runasnonroot/README.md) | Intermediate | CKAD, CKS | 10 min |
| [S220 Ingress: /api/v1 returns 404 and / returns 503](s220-ingress-pathtype-port/README.md) | Intermediate | CKA, CKAD | 12 min |
| [S221 Inventory report: custom columns, sorted output and a jsonpath value](s221-inventory-report/README.md) | Intermediate | CKA, CKAD | 12 min |
| [S222 Audit policy: the first matching rule wins](s222-audit-rule-order/README.md) | Advanced | CKS | 12 min |
| [S223 Kubelet config: anonymous access, AlwaysAllow and the read-only port](s223-kubelet-hardening/README.md) | Advanced | CKS, CKA | 10 min |
| [S224 Helm release drift: someone scaled it with kubectl](s224-helm-drift/README.md) ⚠ partly simulator-based | Intermediate | CKA, CKAD | 12 min |
| [S225 Kustomize: the patch builds without error and changes nothing](s225-kustomize-patch-target/README.md) | Intermediate | CKA, CKAD | 12 min |
| [S226 Migrate an Ingress to the Gateway API](s226-ingress-to-gateway/README.md) | Advanced | CKA | 15 min |
| [S227 Game day: five independent faults in the bazaar](s227-gameday-five/README.md) | Expert | CKA, CKAD | 35 min |
| [S228 Game day (CKS): four hardening gaps in one namespace](s228-gameday-cks/README.md) | Expert | CKS | 30 min |
| [S229 Symptom set: three pods Pending, three different causes](s229-pending-three-causes/README.md) | Intermediate | CKA | 15 min |
| [S230 Symptom set: three CrashLoopBackOff pods, three different causes](s230-crashloop-three-causes/README.md) | Intermediate | CKA, CKAD | 15 min |
| [S231 Symptom set: three Services answer nothing, three different causes](s231-noendpoints-three-causes/README.md) | Intermediate | CKA, CKAD | 15 min |
| [S232 Symptom set: three CreateContainerConfigError pods, three different causes](s232-configerror-three-causes/README.md) | Intermediate | CKA, CKAD | 15 min |
| [S233 A noisy namespace: fix the one real fault, leave the rest alone](s233-noisy-namespace/README.md) | Advanced | CKA, CKAD | 20 min |
| [S234 Upgrade the cluster when a PodDisruptionBudget blocks the first drain](s234-upgrade-through-pdb/README.md) ⚠ partly simulator-based | Expert | CKA | 25 min |
| [S235 Recover a half-finished upgrade left by the night shift](s235-half-finished-upgrade/README.md) ⚠ partly simulator-based | Expert | CKA | 25 min |
| [S236 Restore the one deleted object from last night's backup, not all of them](s236-selective-restore/README.md) | Advanced | CKA | 15 min |
| [S237 Observability: read the sidecar, keep the evidence, then fix the probes](s237-observability-evidence/README.md) | Advanced | CKAD | 18 min |
| [S238 Two workers, one taint, one rule too strict: get everything running](s238-two-workers-four-rules/README.md) | Advanced | CKA | 20 min |
| [S239 Add a context, then do three jobs in three clusters](s239-add-context-then-work/README.md) | Intermediate | CKA, CKAD | 15 min |
| [S240 Incident: checkout is down (three faults)](s240-incident-checkout-down/README.md) | Expert | CKA, CKAD | 25 min |
| [S241 Incident: the night deploy that stalled](s241-incident-night-deploy/README.md) | Expert | CKA, CKAD | 25 min |
| [S242 Incident: the reporting tier will not start](s242-incident-data-tier/README.md) | Expert | CKA, CKAD | 22 min |
| [S243 Incident: work stopped landing after maintenance](s243-incident-node-trouble/README.md) | Expert | CKA | 22 min |
| [S244 Keep the data: Retain, Released and re-bind a PV](s244-pv-retain-released/README.md) | Advanced | CKA | 12 min |
| [S245 Legacy master label: Pending after a cluster rebuild](s245-legacy-master-selector/README.md) | Intermediate | CKA | 10 min |
| [S246 Replace a long-lived token Secret with a projected token](s246-no-longlived-token/README.md) | Advanced | CKA, CKAD, CKS | 12 min |
| [S247 Ingress that never serves: class, TLS Secret, backend port](s247-ingress-three-faults/README.md) | Advanced | CKA, CKAD | 15 min |
| [S248 Audit log hunt: who is flooding the API server?](s248-audit-api-flood/README.md) | Advanced | CKS, CKA | 15 min |
| [S249 Node auto-updates and a network setting: stage the rollout](s249-node-autoupdate-plan/README.md) | Advanced | CKA | 12 min |
| [S250 Registry rate limit: three Deployments stuck on pulls](s250-registry-rate-limit/README.md) | Advanced | CKA, CKAD | 12 min |
| [S251 Pin the image, then forbid `:latest` for the namespace](s251-forbid-latest/README.md) | Expert | CKS, CKAD | 15 min |
| [S252 Rotate an immutable Secret by name (v1 → v2)](s252-rotate-immutable-secret/README.md) | Advanced | CKAD, CKA | 10 min |
| [S253 It came back: the release job re-applies the bad image](s253-came-back-source-of-truth/README.md) | Advanced | CKA, CKAD | 15 min |
| [S254 It came back: the autoscaler undoes the manual scale](s254-came-back-hpa/README.md) | Advanced | CKA, CKAD | 12 min |
| [S255 It came back: the pipeline re-applies the stale manifest](s255-came-back-pipeline-file/README.md) | Advanced | CKAD, CKA | 12 min |
| [S256 Four workers, one is flooding its log: find it and quiet it](s256-logs-find-noisy/README.md) | Intermediate | CKAD, CKA | 10 min |
| [S257 Every pod NotReady at once: the probe checks a dependency](s257-readiness-downstream/README.md) | Advanced | CKAD, CKA | 12 min |
| [S258 Deploys drop requests: give pods time to drain](s258-graceful-shutdown/README.md) | Advanced | CKAD | 10 min |
| [S259 CRD accepts anything: add a required field and an enum](s259-crd-required-fields/README.md) | Advanced | CKA, CKAD | 15 min |
| [S260 Remove a CRD without losing its data](s260-crd-delete-cascade/README.md) | Advanced | CKA | 10 min |
| [S261 Two init containers in the wrong order](s261-init-order/README.md) | Intermediate | CKAD | 8 min |
| [S262 A memory-backed emptyDir with no ceiling](s262-emptydir-memory/README.md) | Advanced | CKAD, CKA | 10 min |
| [S263 Debug sidecar cannot see the app process](s263-share-process-ns/README.md) | Intermediate | CKAD, CKA | 8 min |
| [S264 Floating tag: two nodes, two builds](s264-patch-level-pin/README.md) | Intermediate | CKAD, CKS | 8 min |
| [S265 The ConfigMap changed but the app still sees the old file](s265-subpath-no-update/README.md) | Advanced | CKAD, CKA | 10 min |
| [S266 Speed run: five objects, no YAML file](s266-imperative-only/README.md) | Beginner | CKAD, CKA | 8 min |
| [S267 `kubectl explain` treasure hunt](s267-explain-hunt/README.md) | Beginner | CKAD, CKA | 8 min |
| [S268 Generate YAML, edit it, apply it](s268-dry-run-edit/README.md) | Beginner | CKAD, CKA | 8 min |
| [S269 Mixed five: small tasks, one clock](s269-exam-mixed-five/README.md) | Intermediate | CKAD, CKA | 10 min |
| [S270 The rollout nobody finished: paused, risky, no history](s270-paused-rollout/README.md) | Advanced | CKA, CKAD | 12 min |
| [S271 Slow but not crashing: a CPU limit is throttling the API](s271-cpu-throttle/README.md) | Advanced | CKA, CKAD | 10 min |
| [S272 Rotated the Secret, nothing changed: env versus volume, and a newline](s272-secret-env-vs-volume/README.md) | Advanced | CKAD, CKS | 12 min |
| [S273 Locked down and now nothing resolves: egress without DNS](s273-netpol-blocks-dns/README.md) | Advanced | CKA, CKS, CKAD | 12 min |
| [S274 Works from one namespace, blocked from another: the label is missing](s274-netpol-namespace-label/README.md) | Advanced | CKA, CKS | 10 min |
| [S275 The agent pod comes back every time you delete it](s275-daemonset-comes-back/README.md) | Intermediate | CKA | 10 min |
| [S276 Pods return after delete: find the owner and retire the workload](s276-orphan-owner/README.md) | Beginner | CKAD, CKA | 8 min |
| [S277 Drain hangs on a StatefulSet: the budget allows zero disruptions](s277-pdb-statefulset-drain/README.md) | Advanced | CKA | 12 min |
| [S278 Linux: find the log files and count the errors](s278-linux-find-logs/README.md) | Beginner | CKA | 8 min |
| [S279 Linux: shared folder, private key, runnable script](s279-linux-permissions/README.md) ⚠ partly simulator-based | Beginner | CKA | 8 min |
| [S280 Linux: back up a folder with tar and restore one file](s280-linux-tar-backup/README.md) | Beginner | CKA | 8 min |
| [S281 Linux: answer questions from an access log](s281-linux-access-log/README.md) | Beginner | CKA | 8 min |
| [S282 Policy engine: which of these Pods would the policy block?](s282-policy-read/README.md) | Intermediate | CKS | 8 min |
| [S283 Policy engine: write a policy that blocks the latest tag](s283-policy-write/README.md) | Intermediate | CKS | 12 min |
| [S284 Chain: users get errors, three things are wrong](s284-chain-503/README.md) | Intermediate | CKA | 15 min |
| [S285 Chain: a rollout that fails three different ways](s285-chain-rollout/README.md) | Intermediate | CKA, CKAD | 15 min |
| [S286 Chain: reachable from one namespace, not from another](s286-chain-cross-ns/README.md) | Advanced | CKA, CKS | 15 min |
| [S287 Chain: the CI account is forbidden to deploy](s287-chain-ci-forbidden/README.md) | Intermediate | CKA, CKS | 12 min |
| [S288 Storage: a claim that is Pending and not broken](s288-wffc-pending/README.md) | Beginner | CKA | 8 min |
| [S289 Storage: a claim with no class and no default](s289-no-default-class/README.md) | Intermediate | CKA | 10 min |
| [S290 Storage: StatefulSet claims name a class that does not exist](s290-sts-missing-class/README.md) | Intermediate | CKA | 12 min |
