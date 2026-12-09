# Kubernetes coding standards — {{PROJECT}}

> **Starting point — review and customize.** These are sane defaults so code is consistent from
> day one. Change anything that doesn't fit your team.
>
> **Cross-cutting.** Kubernetes manifests and Helm charts describe how the project runs on a
> cluster, whatever language it is written in. Record real decisions (the cluster and who runs
> it, Helm or Kustomize for the project's own manifests, whether deploys are pushed from CI or
> pulled by a GitOps tool) in an ADR and link it from this file.

**Baseline:** manifests in YAML, kept in version control and applied declaratively, and charts
for Helm 3 or later (`apiVersion: v2` in `Chart.yaml`). Follow Kubernetes'
[configuration good practices](https://kubernetes.io/blog/2025/11/25/configuration-good-practices/)
and Helm's [Chart Best Practices Guide](https://helm.sh/docs/chart_best_practices/). Validate
every rendered manifest with **[kubeconform](https://github.com/yannh/kubeconform)**, lint
charts with **`helm lint --strict`**, and check configuration against security and reliability
rules with **[KubeLinter](https://github.com/stackrox/kube-linter)** or
**[Polaris](https://polaris.docs.fairwinds.com/)**. Pin the tool versions in CI so the standard
is enforced, not just documented. The images a cluster runs follow [`docker.md`](docker.md); a
cluster provisioned as code follows [`terraform.md`](terraform.md); the CI job that deploys
follows [`github-actions.md`](github-actions.md) or [`gitlab-ci.md`](gitlab-ci.md), whichever
the project's CI runs on.

## Naming
- Object names in lower case, with letters, digits, and dashes (`api`, `api-worker`), named for
  what the workload does. Chart names follow the same rule; Helm rejects upper case, underscores,
  and dots.
- In a chart, each resource gets its own template file named for its kind (`api-deployment.yaml`,
  `api-service.yaml`); helpers go in `_helpers.tpl`. Outside a chart, keep the objects for one
  app together, in one file or one directory applied as a unit (`kubectl apply -f api/`).
- Values keys in `camelCase`, starting with a lower-case letter (`replicaCount`). Name every
  defined template with the chart's name first (`mychart.fullname`), since a defined template is
  visible to the chart and all its subcharts.

## Labels, annotations & documentation
- Put the [recommended labels](https://kubernetes.io/docs/concepts/overview/working-with-objects/common-labels/)
  on every object: `app.kubernetes.io/name`, `/instance`, `/version`, `/component`, `/part-of`,
  and `/managed-by`. In a chart, set them once in a helper and include it everywhere.
- A Deployment's `selector` can't change once it exists, so select only on labels that never
  change between releases (`app.kubernetes.io/name` and `/instance`), never on `/version`.
- Use a label when Kubernetes or an operator selects on it, an annotation for anything else.
  Explain why an object exists or does something surprising in a `kubernetes.io/description`
  annotation, which stays on the live object, or a `#` comment in the manifest.
- Write booleans as `true` or `false`, never `yes`, `no`, `on`, or `off`, and quote a string that
  looks like a boolean or a number (`"yes"`, `"1.10"`).
- Every chart has a `README.md` that says what it installs and lists its values.

## Namespaces & environments
- Deploy into a namespace you created for the app, not `default`, and never name one with the
  `kube-` prefix, which Kubernetes reserves.
- A namespace is the boundary for RBAC, quotas, NetworkPolicies, and Pod Security, and the
  boundary inside one is weak: give workloads that need different trust their own namespaces.
- Keep environments apart by namespace at least; whether production gets its own cluster is the
  Environments architecture doc's call.
- Charts never set `metadata.namespace`; the namespace comes from `--namespace` (or the GitOps
  tool) at deploy time.

## Declarative configuration
- **Version control is the source of truth.** The cluster changes only when a reviewed commit is
  applied by the pipeline (or by the GitOps tool watching the repository), never from a laptop.
  Review `kubectl diff` (or the rendered chart diff) before `kubectl apply`.
- Manage each object with one technique. Don't `kubectl edit`, `scale`, or `patch` an object the
  repository owns; a change made by hand in an incident goes back into the repository straight
  after, or the next apply undoes it.
- Use the latest stable API version for every kind (`kubectl api-resources` lists them), and
  replace deprecated ones before the cluster upgrade that removes them.
- Leave out fields that only restate a Kubernetes default; a short manifest is easier to review.
- **Run workloads under a controller**: a Deployment for a stateless service, a StatefulSet for
  one that needs stable identity or storage, a Job or CronJob for work that finishes. Never a bare
  Pod outside a test.
- Reach a Service by its DNS name (`api.<namespace>.svc`), not the injected `*_SERVICE_HOST`
  variables, which exist only for Services created before the Pod.
- Configuration that differs between environments goes in a ConfigMap or chart values, not baked
  into the image, so the image that passed the tests is the one every environment runs.

## Images
- **Pin every image by tag and digest** (`image: registry.example.com/api:1.4.2@sha256:<digest>`).
  Kubernetes pulls by the digest, which can't be moved to new content; the tag is for readers.
  Never `latest` or another floating tag (`head`, `canary`), and never leave the tag out, which
  means `latest`.
- Leave `imagePullPolicy` unset with a digest pin; it defaults to `IfNotPresent`, which is right
  for content that can't change.
- How images are built, tagged, scanned, and kept current is [`docker.md`](docker.md)'s.

## Resources & probes
- **Every container sets CPU and memory requests and a memory limit.** The scheduler places Pods
  by their requests; a container that goes over its memory limit is killed. A CPU limit throttles
  rather than kills: set one where the ADR wants a hard cap.
- Write memory in `Mi` or `Gi`. A lower-case `m` means thousandths, so `400m` of memory is
  0.4 bytes.
- Give each namespace a LimitRange (default requests and limits for any container that omits
  them) and a ResourceQuota, so one workload can't take the whole cluster.
- **Readiness probe on every container that serves traffic**, so it gets requests only when it
  can answer them. It may also check the back ends the app can't work without.
- **Liveness probe only for a failure a restart fixes**, such as a deadlock; an app that exits
  when it breaks doesn't need one. It checks the process itself, never a database or another
  service: restarting every replica because a dependency is down turns one outage into a
  cascade.
- Give an app that starts slowly a **startup probe** on the same check, with
  `failureThreshold × periodSeconds` covering its worst-case start, rather than a long
  `initialDelaySeconds` on the liveness probe.
- Probe a dedicated, cheap health endpoint (`/healthz`, `/readyz`, or the gRPC health service)
  that returns a small body. Prefer `httpGet`, `grpc`, or `tcpSocket` to `exec`, which costs CPU on
  every check.

## Security
- **Every Pod meets the
  [Restricted Pod Security Standard](https://kubernetes.io/docs/concepts/security/pod-security-standards/#restricted).**
  In `securityContext`: `runAsNonRoot: true` with the image's fixed non-root UID (as
  [`docker.md`](docker.md) builds it), `allowPrivilegeEscalation: false`,
  `capabilities: { drop: ["ALL"] }` (add back only `NET_BIND_SERVICE`, and only if needed), and
  `seccompProfile: { type: RuntimeDefault }`. No `privileged`, `hostNetwork`, `hostPID`,
  `hostIPC`, `hostPort`, or `hostPath` volumes.
- Also set `readOnlyRootFilesystem: true`, mounting an `emptyDir` for each path the app writes to.
  The Restricted profile doesn't require it, but a container that can't change its own files is
  harder to tamper with.
- Have the cluster enforce the standard: label each app namespace
  `pod-security.kubernetes.io/enforce: restricted` (and `warn: restricted`), so a non-compliant
  Pod is rejected at admission, not found in review. A rule Pod Security Admission can't express
  goes in a policy engine — Kubernetes' built-in ValidatingAdmissionPolicy, Kyverno, or OPA
  Gatekeeper — chosen in an ADR, with its policies kept in version control beside the manifests.
- **Each workload runs under its own ServiceAccount**, with `automountServiceAccountToken: false`
  unless it calls the Kubernetes API. When it does, grant least privilege with
  [RBAC](https://kubernetes.io/docs/concepts/security/rbac-good-practices/): a Role and
  RoleBinding in its namespace rather than cluster-wide bindings, named verbs and resources rather
  than wildcards, and never `cluster-admin`. Treat `list` or `watch` on Secrets, the right to
  create Pods, and the `escalate`, `bind`, and `impersonate` verbs as admin rights, since each
  reaches far beyond what it names.
- Give a workload cloud access through the platform's workload identity, which hands the Pod
  short-lived credentials, never a static cloud key stored in a Secret.
- **Default-deny NetworkPolicies** in every app namespace, for ingress and egress, then a policy
  per workload allowing only the traffic it needs. Default-deny egress blocks DNS too, so allow
  egress to the cluster's DNS service. Confirm the cluster's network plugin enforces
  NetworkPolicies; without one they are accepted and do nothing.
- Scan manifests and charts for misconfiguration as the S0 checklist's *Infrastructure* rows
  (`runbooks/security-review-s0-checklist.md`) say, and review the cluster's exposure and access
  at each S1 review (`runbooks/security-review-s1-checklist.md`).

## Secrets
- **No secret values in manifests, chart values, or anything committed.** A Secret's `data` is
  base64, which is encoding, not encryption.
- Keep secrets in an external store (the secret manager the Infrastructure & Deployment
  architecture doc's production-secrets decision names) and deliver them with the
  [Secrets Store CSI Driver](https://secrets-store-csi-driver.sigs.k8s.io/) or an operator that
  syncs the store into Secrets. The repository holds only the reference to each secret.
- Have the cluster encrypt Secrets at rest, which it doesn't do by default; on a managed
  platform it is a cluster setting, provisioned as [`terraform.md`](terraform.md) says.
- Mount a secret only into the container that needs it, and keep `get`, `list`, and `watch` on
  Secrets to the few identities that need them. The app never logs a secret value. Rotation
  follows `runbooks/secrets-rotation.md`.

## Availability & rollout
- Run at least two replicas of anything that must stay up, and give it a
  **PodDisruptionBudget** (`minAvailable` or `maxUnavailable`, not both) so draining a node
  can't take every replica down at once. Never set `maxUnavailable: 0` or `minAvailable` equal to
  the replica count: either blocks every node drain. Set
  `unhealthyPodEvictionPolicy: AlwaysAllow`, so a Pod that is already failing doesn't block a
  drain either.
- Deployments roll out with the default `RollingUpdate`. Use `Recreate` only when two versions
  can't run side by side, and don't set `revisionHistoryLimit: 0`, which removes rollback.
- **Shut down gracefully.** Kubernetes sends `SIGTERM` (the app handles it as
  [`docker.md`](docker.md) says) at the same time as it starts removing the Pod from its Service,
  then kills it after `terminationGracePeriodSeconds` (30 by default). On `SIGTERM` the app stops
  taking new work and finishes what it has; raise the grace period if that takes longer. A
  `preStop` hook runs inside the same grace period.
- Run one-off work such as a database migration as a Job, once per release, not in every
  replica's startup.

## Helm charts
- `Chart.yaml`: `apiVersion: v2`, a SemVer 2 `version` bumped on every chart change, and a quoted
  `appVersion` matching the app release it deploys.
- `values.yaml`: flat rather than nested where you can, strings quoted, and every value
  documented by a comment that starts with its name (`# replicaCount is the number of …`). Add a
  `values.schema.json` so a mistyped or missing value fails `install`, `upgrade`, `lint`, and
  `template`.
- Templates: `{{ .Values.foo }}` with spaces inside the braces, `{{-` and `-}}` to trim the
  whitespace a directive leaves behind, two-space indentation, and `{{/* */}}` comments to
  explain a template.
- ServiceAccounts and RBAC behind values that can turn them off: `serviceAccount.create`,
  `serviceAccount.name`, and `rbac.create` (default `true`).
- CRDs go in `crds/`. Helm installs them but never upgrades or deletes them, so a CRD change is
  its own deliberate step.
- **Dependencies** in `Chart.yaml` take a patch-level range (`version: ~1.2.3`) and an `https://`
  or `oci://` repository; commit the `Chart.lock` that `helm dependency update` writes, and build
  from it with `helm dependency build`. An optional dependency gets a
  `condition: <name>.enabled`.
- A third-party chart installed on its own is pinned to an exact `--version` (or digest, for an
  OCI chart), with the project's values file committed. Read its default values and release notes
  before each upgrade, and review the rendered diff.

## Kustomize
- If the ADR picks Kustomize over Helm for the project's own manifests, keep a `base/` that
  every environment shares and an `overlays/<env>/` per environment holding only what differs,
  applied with `kubectl apply -k overlays/<env>`. Pin remote bases to a tag or commit. Helm still
  installs third-party charts.

## Testing
- Every change renders (`helm template`, or `kustomize build` for each overlay) and passes
  `kubeconform -strict`, set with `-kubernetes-version` to the cluster's version and a
  `-schema-location` for each CRD the manifests use, plus `helm lint --strict` and KubeLinter or
  Polaris, in CI on each pull request.
- Smoke-test every chart: install it into a throwaway cluster (kind, or a short-lived namespace in
  a test cluster), wait for its rollout, and run its `helm test` hooks.
- There is no line coverage for manifests: aim for every chart and overlay rendered and
  validated on every change, and a smoke-test install of each.
