# Learn Argo CD 🐙

<div align="center">

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Argo CD Version](https://img.shields.io/badge/Argo%20CD-3.5+-EF7B4D.svg?logo=argo)](https://argo-cd.readthedocs.io/en/stable/)
[![CI](https://github.com/TheLearningHubOrg/learn-argocd/actions/workflows/ci.yml/badge.svg)](https://github.com/TheLearningHubOrg/learn-argocd/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/TheLearningHubOrg/learn-argocd)](https://github.com/TheLearningHubOrg/learn-argocd/releases)
[![GitOps](https://img.shields.io/badge/GitOps-pull--based%20delivery-purple.svg)](https://opengitops.dev/)
[![Kubernetes](https://img.shields.io/badge/Kubernetes-1.33--1.36-326CE5.svg?logo=kubernetes)](https://argo-cd.readthedocs.io/en/stable/operator-manual/installation/#tested-versions)

**From your first Application to a staff-level GitOps platform: Argo CD 3.5 on Kubernetes, taught with a real repo you can sync.**  
Applications and AppProjects, sync policies, diffing, waves and hooks, Lua health checks, ApplicationSets, multi-cluster delivery, SSO and RBAC, sharding, progressive delivery and disaster recovery.

[Getting Started](#1-stage-1-gitops-foundations--argo-cd-architecture) • [Applications & Sync](#2-stage-2-applications-projects--sync-policies) • [Internals](#3-stage-3-reconciliation-internals-diffing-waves-hooks--health) • [Scaling Delivery](#4-stage-4-scaling-delivery-app-of-apps-applicationsets--multi-cluster) • [Security](#5-stage-5-security-sso-rbac-multi-tenancy--secrets) • [Operations](#6-stage-6-operations-ha-sharding-observability--disaster-recovery) • [Interview Prep](#7-stage-7-staff-argo-cd-platform-engineer-interview-handbook--cheatsheet)

<br/>

<a href="https://www.buymeacoffee.com/manthanank">
  <img src="public/bmc-button.svg" alt="Buy Me A Coffee" width="180">
</a>

</div>

---

## 🗺️ 7-Stage Pedagogical Roadmap

```mermaid
flowchart LR
    S1["Stage 1: GitOps & Architecture"] --> S2["Stage 2: Applications, Projects & Sync"]
    S2 --> S3["Stage 3: Reconciliation Internals"]
    S3 --> S4["Stage 4: App of Apps & ApplicationSets"]
    S4 --> S5["Stage 5: SSO, RBAC & Secrets"]
    S5 --> S6["Stage 6: HA, Sharding & DR"]
    S6 --> M["Masterclasses M1-M5"]
    M --> S7["Stage 7: Staff Interview Handbook"]
```

| Stage | Focus Domain | Core Concepts & Engineering Outcomes |
| :--- | :--- | :--- |
| **Stage 1** | **GitOps Foundations & Argo CD Architecture** | The four GitOps principles, pull versus push delivery, the seven Argo CD components (`argocd-server`, `argocd-repo-server`, `argocd-application-controller`, Redis, Dex, ApplicationSet and notifications controllers), installing 3.5 with `kubectl apply --server-side`, `argocd login`, and syncing the starter `guestbook-dev` Application. |
| **Stage 2** | **Applications, Projects & Sync Policies** | Every field of `Application.spec`, Kustomize/Helm/directory/OCI sources, multi-source apps, `automated` with `prune` and `selfHeal`, sync options (`CreateNamespace`, `ServerSideApply`, `PruneLast`, `ApplyOutOfSyncOnly`), `AppProject` guardrails and sync windows, declarative repository secrets, and pre-push validation with `kubeconform`. |
| **Stage 3** | **Reconciliation Internals: Diffing, Waves, Hooks & Health** | The refresh loop and `timeout.reconciliation`, repo-server caching and `manifest-generate-paths`, three diff strategies and `ignoreDifferences`, annotation-based resource tracking, phases, waves and kind ordering, hook delete policies, and Lua health checks tested offline with `argocd admin settings resource-overrides health`. |
| **Stage 4** | **Scaling Delivery: App of Apps, ApplicationSets & Multi-Cluster** | Bootstrapping with an app of apps, ApplicationSet generators (list, git, cluster, matrix, pull request), Go templates, progressive syncs, registering clusters, and environment promotion. |
| **Stage 5** | **Security: SSO, RBAC, Multi-Tenancy & Secrets** | OIDC and Dex, `argocd-rbac-cm` policies, project roles and tokens, apps in any namespace, sync impersonation, Source Integrity, and secrets with External Secrets or Sealed Secrets. |
| **Stage 6** | **Operations: HA, Sharding, Observability & Disaster Recovery** | The HA manifests, controller sharding algorithms, repo-server scaling, Prometheus metrics and alerts, notifications, upgrades, and backup and restore with `argocd admin export`. |
| **Masterclasses** | **Rollouts, rendered manifests, plugins, promotion, flagship platform** | Canary and blue-green with Argo Rollouts, the Source Hydrator, config management plugins and resource actions, promotion pipelines, and a multi-cluster platform blueprint. |
| **Stage 7** | **Staff Interview Handbook** | 40+ interview Q&As on internals, failure modes, design trade-offs and debugging scenarios, plus a one-page cheatsheet. |

The examples are **YAML manifests** (Kubernetes objects, Kustomize overlays and Argo CD's own CRDs), because that is what Argo CD reads and what you will write every day. The checks that prove the manifests behave are **Bash** scripts built on `kubectl`, `kubeconform`, `yq`, `jq` and the `argocd` CLI, the tools Argo CD operators use at the command line. Argo CD is written in Go, but you only need Go to write a plugin or contribute upstream, so no Go appears in the starter project.

---

## 🆕 Argo CD Versions, What's New & Migration

Argo CD ships a minor release roughly every three months and patches the three most recent minors. On 3 November 2026 those are 3.5 (current stable, 3.5.7), 3.4 and 3.3, with 3.6 in release-candidate testing. This guide targets 3.5.

### V.1 Release Timeline

```mermaid
timeline
    title Argo CD releases that matter for this guide
    section 2.x
      2.3 (Mar 2022) : ApplicationSet controller ships inside Argo CD
      2.5 (Oct 2022) : ServerSideApply sync option
      2.6 (Feb 2023) : Multi-source Applications (beta)
      2.10 (Feb 2024) : PostDelete hooks
      2.14 (Feb 2025) : Last 2.x minor
    section 3.0 (May 2025)
      Secure defaults : annotation tracking, fine-grained RBAC, logs RBAC
    section 3.1 - 3.4
      3.1 (Aug 2025) : OCI sources, automated.enabled, CLI plugins
      3.2 (Nov 2025) : CronJob health, server-side diff in the CLI
      3.3 (Feb 2026) : PreDelete hooks, reverse-wave pruning, SSA install
      3.4 (May 2026) : Missing health only when every resource is missing
    section 3.5 (Aug 2026, current stable)
      Helm 4 and Source Integrity : impersonation for all API operations
```

### V.2 Compatibility Matrix

| Argo CD | Released | Supported until | Kubernetes versions tested | Bundled Helm | Notes |
| --- | --- | --- | --- | --- | --- |
| 3.6 | release candidate | not yet released | current stable | current stable | Do not run an RC in production. |
| **3.5** | Aug 2026 | until 3.8 ships | 1.33, 1.34, 1.35, 1.36 | 4.2.1 (Kustomize 5.8.1) | Current stable. Helm 4, React 19 UI, Source Integrity, repo-server mTLS. |
| 3.4 | May 2026 | until 3.7 ships | 1.32, 1.33, 1.34, 1.35 | 3.19.4 (Kustomize 5.8.1) | Cluster version stored as `vMajor.Minor.Patch`. |
| 3.3 | Feb 2026 | until 3.6 ships | 1.32, 1.33, 1.34, 1.35 | 3.19.2 (Kustomize 5.8.0) | Install and upgrade need server-side apply. |
| 3.2 | Nov 2025 | end of life | - | 3.18.4 | Upgrade. |
| 3.1 | Aug 2025 | end of life | - | 3.18.4 | Upgrade. |
| 3.0 | May 2025 | end of life | - | 3.17.1 | Upgrade. |
| 2.14 and older | Feb 2025 and earlier | end of life | - | 3.x | Upgrade through 3.0 first (see V.4). |

The `argocd` CLI should match the server's minor version. A newer CLI usually works against an older server, but new flags fail with "unknown field" or "not supported by the server" errors.

### V.3 What's New in 3.5

#### Helm 4 renders every Helm source

3.5 replaced the bundled Helm 3 with Helm 4.2. Most charts render the same. The visible break is OCI registries served over plain HTTP: Helm 4 refuses them unless the repository says so explicitly, and `spec.source.helm.version: v3` is now ignored.

```yaml
# Before (3.4): a plain-HTTP OCI registry worked without extra settings.
apiVersion: v1
kind: Secret
metadata:
  name: charts-internal
  namespace: argocd
  labels:
    argocd.argoproj.io/secret-type: repository
stringData:
  type: helm
  enableOCI: "true"
  url: registry.internal:5000/charts
---
# After (3.5): say that the registry speaks plain HTTP.
apiVersion: v1
kind: Secret
metadata:
  name: charts-internal
  namespace: argocd
  labels:
    argocd.argoproj.io/secret-type: repository
stringData:
  type: helm
  enableOCI: "true"
  url: registry.internal:5000/charts
  insecureOCIForceHttp: "true"
```

Do not combine `insecureOCIForceHttp` with `insecure` (skip TLS verification) on the same repository: Helm 4 drops the plain-HTTP flag when both are set and the pull fails with `http: server gave HTTP response to HTTPS client`.

#### Source Integrity replaces `signatureKeys`

GnuPG commit verification moved into a policy block that can treat repositories differently and can verify the whole history, not only the commit being synced.

```yaml
# Before: one list of trusted keys, HEAD-only verification for every repo.
apiVersion: argoproj.io/v1alpha1
kind: AppProject
metadata:
  name: guestbook
  namespace: argocd
spec:
  signatureKeys:
    - keyID: D56C4FCA57A46444
---
# After: per-repo policies. "head" checks the synced commit or tag,
# "strict" checks it and every ancestor, "none" turns checking off.
apiVersion: argoproj.io/v1alpha1
kind: AppProject
metadata:
  name: guestbook
  namespace: argocd
spec:
  sourceIntegrity:
    git:
      policies:
        - repos:
            - url: "https://github.com/TheLearningHubOrg/*"
          gpg:
            mode: strict
            keys:
              - D56C4FCA57A46444
```

`signatureKeys` still works with a warning, but the two fields cannot be combined in one project.

#### Impersonation covers every API operation

With `application.sync.impersonation.enabled: "true"` in `argocd-cm`, Argo CD has always synced as the service account named in the project's `destinationServiceAccounts`. In 3.5 the API server uses the same account for logs, events, resource deletes and resource actions, so a project's blast radius is the same in the UI as in a sync.

```yaml
apiVersion: argoproj.io/v1alpha1
kind: AppProject
metadata:
  name: guestbook
  namespace: argocd
spec:
  destinationServiceAccounts:
    - server: https://kubernetes.default.svc
      namespace: guestbook-dev
      defaultServiceAccount: guestbook-deployer
```

The `guestbook-deployer` service account now also needs `get` on `pods/log` and `list` on `events`, or log and event views return 403.

#### Glob patterns in Helm `valueFiles`

```yaml
# Before: every values file listed by hand.
source:
  helm:
    valueFiles:
      - envs/common.yaml
      - envs/eu-west-1.yaml
---
# After (3.5): a doublestar glob; matches are passed to helm template in order.
source:
  helm:
    valueFiles:
      - envs/*.yaml
```

#### Smaller changes worth knowing

| Change | Effect |
| --- | --- |
| UI moved from React 16 to React 19 | UI extensions must externalize `react/jsx-runtime` and be rebuilt. |
| Optional mTLS between components and the repo-server | Create the `argocd-repo-server-mtls` Secret and every component picks it up. |
| `webhook.refresh.jitter` in `argocd-cm` | Spreads refreshes after a burst of webhook events (a bulk merge). |
| Event-listing gRPC methods return an Argo CD `EventList` | Regenerate custom gRPC clients; REST and the CLI are unaffected. |
| SSH repos without credentials verify host keys from `argocd-ssh-known-hosts-cm` | Move any host keys baked into a custom repo-server image into that ConfigMap. |

### V.4 Migration Guide (3.4 → 3.5, and from 2.x)

Upgrade one minor at a time and read the upgrade notes for each hop. The commands below assume the plain-manifest install used in this guide.

```bash
# 1. Back up every Argo CD object (Applications, projects, settings, secrets).
argocd admin export -n argocd > argocd-backup-$(date +%F).yaml

# 2. Check for 3.5 breakers before touching the cluster.
#    Plain-HTTP OCI registries need insecureOCIForceHttp (see V.3):
kubectl -n argocd get secrets -l argocd.argoproj.io/secret-type=repository \
  -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.data.url}{"\n"}{end}'
#    Projects that still use signatureKeys:
kubectl -n argocd get appprojects -o json | jq -r '.items[] | select(.spec.signatureKeys) | .metadata.name'

# 3. Apply the new manifests. Server-side apply is required since 3.3:
#    the ApplicationSet CRD is larger than the client-side apply annotation limit.
kubectl apply -n argocd --server-side --force-conflicts \
  -f https://raw.githubusercontent.com/argoproj/argo-cd/v3.5.7/manifests/install.yaml

# 4. Wait for the rollout and confirm the server version.
kubectl -n argocd rollout status statefulset/argocd-application-controller
kubectl -n argocd rollout status deployment/argocd-repo-server
argocd version

# 5. Look for apps that changed state after the upgrade.
argocd app list -o wide | grep -v 'Synced  *Healthy'
```

When Argo CD manages itself through an Application, add `ServerSideApply=true` to that Application's `syncOptions` before you bump the version; Argo CD then adds the conflict resolution itself.

Coming from 2.x, the 2.14 → 3.0 hop has the most breaking changes. Check these before you upgrade:

```bash
# Policies that grant update/delete on applications and expect it to cover
# the app's resources: 3.0 no longer lets those verbs inherit.
kubectl -n argocd get cm argocd-rbac-cm -o jsonpath='{.data.policy\.csv}' | grep -E 'applications, *(update|delete)'

# Roles that read logs only because they could "get" applications: 3.0 needs
# an explicit "logs, get" policy.
kubectl -n argocd get cm argocd-rbac-cm -o yaml | grep -c 'logs, get'

# Repositories still configured in argocd-cm (removed in 3.0; use Secrets).
kubectl -n argocd get cm argocd-cm -o jsonpath='{.data.repositories}'
```

### V.5 Deprecations & Breaking Changes

| Version | Deprecated / removed | Replacement | What breaks and how to fix it |
| --- | --- | --- | --- |
| 3.0 | Label-based resource tracking as the default | `application.resourceTrackingMethod: annotation` (new default) | Resources are tracked by the `argocd.argoproj.io/tracking-id` annotation. Apps using `ApplyOutOfSyncOnly=true` must do one full sync after the upgrade so every resource gets the annotation. |
| 3.0 | `update`/`delete` on an application implying the same on its resources | Explicit `applications, update/*` and `applications, delete/*` policies | Users lose the ability to delete pods from the UI. Add sub-resource policies, or set `server.rbac.disableApplicationFineGrainedRBACInheritance: "false"` temporarily. |
| 3.0 | Logs readable by anyone who can get an application | `p, <role>, logs, get, <project>/*, allow` | The Logs tab returns permission denied. Add the policy. |
| 3.0 | `repositories` and `repository.credentials` keys in `argocd-cm` | Secrets labelled `argocd.argoproj.io/secret-type: repository` or `repo-creds` | Apps show "repository not accessible". Move each entry into a Secret. |
| 3.0 | Metrics `argocd_app_sync_status`, `argocd_app_health_status`, `argocd_app_created_time` | `argocd_app_info` (carries `sync_status` and `health_status` labels) | Dashboards and alerts go blank. Rewrite the queries. |
| 3.0 | Resource health persisted in `Application.status.resources` | Health kept in Redis; `controller.resource.health.persist: "true"` restores the old behaviour | Scripts that read per-resource health from the CR see nothing. Use the API or the CLI. |
| 3.0 | ApplicationSet `applyNestedSelectors` | Nested selectors always apply | Matrix and merge generators may produce fewer apps. Review selectors. |
| 3.0 | Dex RBAC on the `sub` claim | `federated_claims.user_id` | Policies written for Dex user IDs stop matching. Rewrite subjects. |
| 3.1 | `/api/v1/applications/{name}/resource/actions` | The `.../resource/actions/v2` endpoint with a JSON body | Old endpoint logs a deprecation warning; switch API clients. |
| 3.2 | Hydrating into the repository root | A non-root `syncSource.path` | Hydrated apps with an empty or `.` path fail. Move them to a subdirectory. |
| 3.3 | Client-side apply of the install manifests | `kubectl apply --server-side --force-conflicts` | `metadata.annotations: Too long` on the ApplicationSet CRD. |
| 3.3 | `--self-heal-backoff-cooldown-seconds` controller flag | The self-heal backoff settings | Flag still accepted with a warning; remove it before it is dropped. |
| 3.4 | `Missing` app health when any resource is missing | `Missing` only when every resource is missing | Automation that waited for `Missing` should check `OutOfSync` instead. |
| 3.5 | Helm 3 and `spec.source.helm.version` | Helm 4 only | Plain-HTTP OCI repos need `insecureOCIForceHttp: "true"`. |
| 3.5 | `AppProject.spec.signatureKeys`, `argocd proj add-signature-key` | `spec.sourceIntegrity.git.policies` | Still works with a warning; cannot be combined with `sourceIntegrity`. |
| 3.5 | `--repo-server-strict-tls` | `--repo-server-ca-cert-path` | Still works with a warning in 3.5; may be removed in 3.6. |

---

## 📋 Table of Contents

- [🆕 Argo CD Versions, What's New & Migration](#-argo-cd-versions-whats-new--migration)
- [1. Stage 1: GitOps Foundations & Argo CD Architecture](#1-stage-1-gitops-foundations--argo-cd-architecture)
  - [1.1 GitOps in Four Principles](#11-gitops-in-four-principles)
  - [1.2 Argo CD Compared with Flux and CI-Driven Deploys](#12-argo-cd-compared-with-flux-and-ci-driven-deploys)
  - [1.3 Architecture: The Components and Where State Lives](#13-architecture-the-components-and-where-state-lives)
  - [1.4 Installing Argo CD 3.5 and the CLI](#14-installing-argo-cd-35-and-the-cli)
  - [1.5 The Starter Project, Line by Line](#15-the-starter-project-line-by-line)
  - [1.6 Your First Application: Imperative, Declarative and Bootstrapped](#16-your-first-application-imperative-declarative-and-bootstrapped)
  - [1.7 Reading Status: Sync, Health and Operation State](#17-reading-status-sync-health-and-operation-state)
  - [1.8 Pitfalls](#18-pitfalls)
  - [1.9 Best Practices](#19-best-practices)
  - [1.10 Hands-on Exercise](#110-hands-on-exercise)
- [2. Stage 2: Applications, Projects & Sync Policies](#2-stage-2-applications-projects--sync-policies)
  - [2.1 Anatomy of an Application](#21-anatomy-of-an-application)
  - [2.2 Source Types: Directory, Kustomize, Helm, OCI and Plugins](#22-source-types-directory-kustomize-helm-oci-and-plugins)
  - [2.3 Multiple Sources](#23-multiple-sources)
  - [2.4 Sync Policy: Manual, Automated, Prune and Self-Heal](#24-sync-policy-manual-automated-prune-and-self-heal)
  - [2.5 Sync Options](#25-sync-options)
  - [2.6 AppProjects as Guardrails](#26-appprojects-as-guardrails)
  - [2.7 Repositories and Credentials](#27-repositories-and-credentials)
  - [2.8 Validating Manifests Before Argo CD Sees Them](#28-validating-manifests-before-argo-cd-sees-them)
  - [2.9 The Everyday CLI: Diff, Sync, History and Rollback](#29-the-everyday-cli-diff-sync-history-and-rollback)
  - [2.10 Pitfalls](#210-pitfalls)
  - [2.11 Best Practices](#211-best-practices)
  - [2.12 Hands-on Exercise](#212-hands-on-exercise)
- [3. Stage 3: Reconciliation Internals: Diffing, Waves, Hooks & Health](#3-stage-3-reconciliation-internals-diffing-waves-hooks--health)
  - [3.1 The Reconciliation Loop](#31-the-reconciliation-loop)
  - [3.2 Manifest Generation and the Repo-Server Cache](#32-manifest-generation-and-the-repo-server-cache)
  - [3.3 Diffing: How Argo CD Decides Something Is OutOfSync](#33-diffing-how-argo-cd-decides-something-is-outofsync)
  - [3.4 Sync Phases, Waves and Kind Order](#34-sync-phases-waves-and-kind-order)
  - [3.5 Resource Hooks in Depth](#35-resource-hooks-in-depth)
  - [3.6 Health Assessment and Custom Lua Checks](#36-health-assessment-and-custom-lua-checks)
  - [3.7 Resource Tracking and Shared Resources](#37-resource-tracking-and-shared-resources)
  - [3.8 Self-Heal, Drift and What Argo CD Will Not Fix](#38-self-heal-drift-and-what-argo-cd-will-not-fix)
  - [3.9 Pitfalls](#39-pitfalls)
  - [3.10 Best Practices](#310-best-practices)
  - [3.11 Hands-on Exercise](#311-hands-on-exercise)
- [4. Stage 4: Scaling Delivery: App of Apps, ApplicationSets & Multi-Cluster](#4-stage-4-scaling-delivery-app-of-apps-applicationsets--multi-cluster)
- [5. Stage 5: Security: SSO, RBAC, Multi-Tenancy & Secrets](#5-stage-5-security-sso-rbac-multi-tenancy--secrets)
- [6. Stage 6: Operations: HA, Sharding, Observability & Disaster Recovery](#6-stage-6-operations-ha-sharding-observability--disaster-recovery)
- [M1. Masterclass: Progressive Delivery with Argo Rollouts](#m1-masterclass-progressive-delivery-with-argo-rollouts)
- [M2. Masterclass: Rendered Manifests & the Source Hydrator](#m2-masterclass-rendered-manifests--the-source-hydrator)
- [M3. Masterclass: Config Management Plugins, Resource Actions & Extensions](#m3-masterclass-config-management-plugins-resource-actions--extensions)
- [M4. Masterclass: Promotion Pipelines Across Environments](#m4-masterclass-promotion-pipelines-across-environments)
- [M5. Masterclass: Flagship Blueprint: A Multi-Cluster GitOps Platform](#m5-masterclass-flagship-blueprint-a-multi-cluster-gitops-platform)
- [7. Stage 7: Staff Argo CD Platform Engineer Interview Handbook & Cheatsheet](#7-stage-7-staff-argo-cd-platform-engineer-interview-handbook--cheatsheet)
- [🧪 Example Projects](#-example-projects)
- [📝 Cheat Sheets](#-cheat-sheets)
- [📚 Resources](#-resources)
- [🤝 Contributing](#-contributing)
- [📄 License](#-license)
- [🙏 Acknowledgments](#-acknowledgments)
- [🌐 Connect with me](#-connect-with-me)
- [☕ Support](#-support)

---

## 1. Stage 1: GitOps Foundations & Argo CD Architecture

This stage explains what GitOps changes about deployment, how Argo CD is built, and how to install it and sync your first Application. You need a working `kubectl`, Docker and a local cluster tool such as kind. At the end you will have Argo CD 3.5 running locally, deploying the guestbook from this repo, and you will be able to read its sync and health status.

```mermaid
flowchart LR
    Dev["Engineer"] -->|"git push"| Git[("Git repo<br/>desired state")]
    Git -->|"poll every 3 min<br/>or webhook"| Argo["Argo CD<br/>in the cluster"]
    Argo -->|"render, diff, apply"| K8s[("Kubernetes API<br/>live state")]
    K8s -->|"watch events"| Argo
    Argo -->|"status: Synced / OutOfSync<br/>Healthy / Degraded"| UI["UI, CLI, notifications"]
```

### 1.1 GitOps in Four Principles

GitOps is a way of running delivery in which a version-controlled repository holds the desired state of a system and software agents inside the environment keep the live state matching it. The OpenGitOps project in the CNCF condenses it into four principles. In plain terms:

| Principle | What it means in practice | How Argo CD meets it |
| --- | --- | --- |
| Declarative | You describe the end state (a Deployment with three replicas), not the steps to get there. | It reads Kubernetes manifests, Kustomize overlays, Helm charts or plugin output. |
| Versioned and immutable | Every desired state is a commit, so history, review and rollback come from Git. | Each sync records the commit SHA it applied; `argocd app history` lists them. |
| Pulled automatically | An agent fetches the desired state; nothing outside the cluster needs write credentials to it. | The application controller and repo-server pull from Git, Helm or OCI registries. |
| Continuously reconciled | The agent keeps comparing and correcting, not only at deploy time. | Every app is re-compared on a timer and on every watch event; `selfHeal` reverts drift. |

The pull model is the part that changes your security posture. In a classic pipeline, the CI system holds a kubeconfig with cluster-admin rights for every environment, so a compromised CI runner is a compromised cluster. With Argo CD, CI only needs permission to push to a Git repository or an image registry; the credentials that can change the cluster never leave it.

```mermaid
flowchart TB
    subgraph Push["Push model: CI deploys"]
        direction LR
        C1["CI job"] -->|"kubectl apply<br/>with cluster credentials"| K1[("Cluster")]
    end
    subgraph Pull["Pull model: GitOps"]
        direction LR
        C2["CI job"] -->|"commit image tag"| G2[("Git")]
        A2["Argo CD in cluster"] -->|"pull"| G2
        A2 -->|"apply"| K2[("Cluster")]
    end
```

GitOps is not "store YAML in Git". A repo of YAML that a pipeline applies once is still push-based: if someone edits the live object, nothing notices. The reconciliation loop is what turns Git into the source of truth rather than a record of intentions.

### 1.2 Argo CD Compared with Flux and CI-Driven Deploys

| Concern | Argo CD | Flux | CI runs `kubectl` or `helm upgrade` |
| --- | --- | --- | --- |
| Delivery model | Pull, from controllers in the cluster | Pull, from controllers in the cluster | Push, from the CI runner |
| Unit of deployment | `Application` CR (source + destination + policy) | `Kustomization` or `HelmRelease` CR plus a `GitRepository`/`OCIRepository` source | A pipeline job |
| UI | Built-in web UI with resource tree, diff, logs | None built in (third-party UIs exist) | The CI system's logs |
| Multi-cluster | One Argo CD can manage many clusters (cluster Secrets) | Usually one Flux per cluster, each pulling its own path | One credential per cluster in CI |
| Helm | Rendered with `helm template`; Helm release history is not used | Uses the Helm SDK; real Helm releases and `helm history` | Real Helm releases |
| Drift detection | Continuous diff, shown per field | Continuous, reported as conditions | None after the job ends |
| Templating many apps | ApplicationSet generators | Kustomize overlays, `postBuild` substitution | Pipeline matrix |
| Access control | Own RBAC, SSO, projects | Kubernetes RBAC only | CI permissions |

Choose Argo CD when several teams share clusters and want a UI, SSO-backed RBAC and one place to see every app. Choose Flux when you prefer pure Kubernetes RBAC, real Helm releases, and a controller per cluster with no central server. CI-driven deploys are fine for a single team with one cluster, as long as you accept that nothing watches for drift.

### 1.3 Architecture: The Components and Where State Lives

```mermaid
flowchart TB
    User["Browser / argocd CLI / CI token"] -->|"HTTPS, gRPC or gRPC-web"| Server["argocd-server<br/>API + UI"]
    Server --> Dex["argocd-dex-server<br/>optional SSO broker"]
    Server -->|"read and write CRs"| KAPI[("Kubernetes API<br/>Application, AppProject CRs")]
    Ctrl["argocd-application-controller<br/>StatefulSet"] -->|"watch CRs, write status"| KAPI
    Ctrl -->|"GenerateManifest gRPC"| Repo["argocd-repo-server<br/>git clone + render"]
    Repo -->|"clone / fetch"| Git[("Git, Helm, OCI")]
    Repo --> Redis[("argocd-redis<br/>cache only")]
    Ctrl --> Redis
    Ctrl -->|"watch + apply"| Dest[("Destination clusters")]
    AppSet["argocd-applicationset-controller"] -->|"create Applications"| KAPI
    Notif["argocd-notifications-controller"] -->|"watch Applications"| KAPI
    Notif --> Hooks["Slack, email, webhooks"]
```

| Component | Kind | Job | Scales by |
| --- | --- | --- | --- |
| `argocd-server` | Deployment | Serves the UI and the gRPC/REST API, authenticates users, enforces RBAC, proxies logs and exec. Holds no state. | Replicas behind a Service |
| `argocd-repo-server` | Deployment | Clones repos, runs Kustomize, Helm, plugins, and returns plain manifests. Stateless apart from a scratch clone directory. | Replicas; `reposerver.parallelism.limit` |
| `argocd-application-controller` | StatefulSet | Watches Applications and every destination cluster, computes diffs and health, runs syncs, writes `.status`. | Shards (one replica per shard), each owning a set of clusters |
| `argocd-applicationset-controller` | Deployment | Turns each ApplicationSet's generators into Application CRs. | Usually one active replica (leader election) |
| `argocd-notifications-controller` | Deployment | Sends messages when Application state matches a trigger. | One replica |
| `argocd-redis` | Deployment (HA: Redis with Sentinel) | Caches rendered manifests, cluster state and app trees. Losing it costs a re-render, not data. | HA manifests |
| `argocd-dex-server` | Deployment | Optional OIDC broker for GitHub, LDAP, SAML and others. Skip it if your IdP speaks OIDC directly. | One replica |
| `argocd-commit-server` | Deployment | Optional. Pushes rendered manifests for the Source Hydrator (M2). | One replica |

Where state lives matters when things break:

- **Desired state** lives in Git (or a Helm or OCI registry). Argo CD never writes to it, except through the optional Source Hydrator.
- **Argo CD's own configuration** lives in Kubernetes: `Application` and `AppProject` CRs, the `argocd-cm`, `argocd-rbac-cm` and `argocd-cmd-params-cm` ConfigMaps, and Secrets for repositories and clusters. Back up these and you can rebuild Argo CD anywhere.
- **Live state** lives in the destination clusters. The controller keeps an in-memory cache of it built from watches.
- **Redis** holds only derived data. You can delete the Redis pod at any time.

### 1.4 Installing Argo CD 3.5 and the CLI

Create a cluster and install the non-HA manifests. Server-side apply is required since 3.3, because the ApplicationSet CRD is larger than the 256 KiB annotation that client-side apply writes.

```bash
kind create cluster --name learn-argocd

kubectl create namespace argocd
kubectl apply -n argocd --server-side --force-conflicts \
  -f https://raw.githubusercontent.com/argoproj/argo-cd/v3.5.7/manifests/install.yaml

kubectl -n argocd rollout status deployment/argocd-server
kubectl -n argocd rollout status statefulset/argocd-application-controller
```

Install the CLI that matches the server, verify it, and log in through a port-forward:

```bash
# Linux and macOS (use argocd-darwin-arm64 on Apple silicon)
VERSION=v3.5.7
curl -fsSLO "https://github.com/argoproj/argo-cd/releases/download/${VERSION}/argocd-linux-amd64"
curl -fsSL "https://github.com/argoproj/argo-cd/releases/download/${VERSION}/cli_checksums.txt" \
  | grep ' argocd-linux-amd64$' | sha256sum -c -
sudo install -m 0755 argocd-linux-amd64 /usr/local/bin/argocd
argocd version --client --short

# Terminal 1: expose the API locally
kubectl -n argocd port-forward service/argocd-server 8080:443

# Terminal 2: log in as admin with the generated password, then change it
argocd admin initial-password -n argocd
argocd login localhost:8080 --username admin --insecure
argocd account update-password
kubectl -n argocd delete secret argocd-initial-admin-secret
```

`--insecure` only skips verification of the self-signed certificate the server generates on first start; use it for a local port-forward and nowhere else. Open <https://localhost:8080> for the UI.

Argo CD ships several install flavours. Pick one deliberately:

| Manifest | What it installs | Use it for |
| --- | --- | --- |
| `manifests/install.yaml` | Everything, cluster-wide RBAC, single replicas | Learning, small teams |
| `manifests/ha/install.yaml` | Same, with multiple replicas and Redis HA (needs 3+ nodes) | Production |
| `manifests/namespace-install.yaml` | Namespace-scoped RBAC; deploys only to namespaces you grant | Tenants who cannot get cluster-admin; install the CRDs separately |
| `manifests/core-install.yaml` | Controller, repo-server, Redis and the ApplicationSet controller; no API server, UI or Dex | Headless GitOps driven with `kubectl` and `argocd --core` |

The community Helm chart (`argo/argo-cd` from `https://argoproj.github.io/argo-helm`) installs the same components with values instead of patches. Its chart version is not the Argo CD version, so pin both: `helm install argocd argo/argo-cd -n argocd --create-namespace --version <chart version>` and check `appVersion` in the chart.

### 1.5 The Starter Project, Line by Line

The repository is itself a GitOps repo. Two top-level directories hold what Argo CD reads:

```text
learn-argocd/
├── gitops/apps/guestbook/          # what runs in the cluster (desired state)
│   ├── base/                       # environment-neutral manifests
│   │   ├── kustomization.yaml
│   │   ├── deployment.yaml         # nginx on 8080, sync-wave 1
│   │   ├── service.yaml
│   │   ├── serviceaccount.yaml
│   │   ├── presync-migrate.yaml    # PreSync hook Job
│   │   ├── postsync-smoke-test.yaml# PostSync hook Job
│   │   └── site/                   # index.html and nginx default.conf
│   └── overlays/
│       ├── dev/                    # namespace guestbook-dev, 1 replica
│       └── prod/                   # namespace guestbook-prod, 3 replicas, PDB
├── argocd/                         # how Argo CD deploys it
│   ├── bootstrap/                  # applied once by hand: platform project + root app
│   ├── apps/                       # synced by the root app: guestbook project + 2 apps
│   ├── applicationsets/            # Stage 4 alternative to argocd/apps
│   └── config/argocd-cm.yaml       # Lua health checks, reconciliation timeout
└── examples/                       # Bash checks: render, validate, policy, order, health
```

Separating `gitops/` (what to run) from `argocd/` (how to deliver it) keeps the two review audiences apart: application teams change overlays, the platform team changes projects and Applications.

The base `kustomization.yaml`:

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization

labels:
  - pairs:
      app.kubernetes.io/name: guestbook
      app.kubernetes.io/part-of: learn-argocd
    includeSelectors: true

resources:
  - serviceaccount.yaml
  - service.yaml
  - deployment.yaml
  - presync-migrate.yaml
  - postsync-smoke-test.yaml

configMapGenerator:
  - name: guestbook-site
    files:
      - site/index.html
      - site/default.conf
```

| Line / API | Role | What happens at runtime |
| :--- | :--- | :--- |
| `labels` with `includeSelectors: true` | Stamps the two labels on every object and into selectors | The Service selector and Deployment selector agree without hand-editing. Do this in the base only: selectors are immutable, so adding a selector label later forces you to delete and recreate the Deployment. |
| `resources` | The files that make up the app | The repo-server runs `kustomize build` over them for each overlay. |
| Hook Jobs in `resources` | Rendered like any manifest | Argo CD reads their `argocd.argoproj.io/hook` annotation and runs them in their phase instead of the Sync phase. |
| `configMapGenerator` | Builds a ConfigMap from files | The name gets a content hash (`guestbook-site-7k9…`) and every reference to it is rewritten, so editing `index.html` changes the pod template and triggers a rolling update. |

The overlay for dev is a few lines because everything else comes from the base:

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: guestbook-dev

resources:
  - ../../base

labels:
  - pairs:
      app.kubernetes.io/environment: dev

replicas:
  - name: guestbook
    count: 1

configMapGenerator:
  - name: guestbook-site
    behavior: merge
    files:
      - site/index.html
```

`behavior: merge` replaces the `index.html` key and keeps `default.conf` from the base. The environment label is added without `includeSelectors`, so dev and prod share the same selector shape.

Run every check in the toolbox image (it bundles `kubectl`, `kubeconform`, `argocd`, `yq` and `jq` at pinned versions):

```bash
docker build -t learn-argocd .
docker run --rm learn-argocd
```

```text
== 01-render/render.sh
  ok   dev renders six objects (two of them hooks)
  ok   prod adds a PodDisruptionBudget
  ...
== 05-health/health.sh
  ok   a Database with no status is Progressing
  ...
All examples passed.
```

### 1.6 Your First Application: Imperative, Declarative and Bootstrapped

An Application ties one source (repo, revision, path) to one destination (cluster, namespace) under one project. Argo CD rejects an Application whose project does not exist, so create the project first:

```bash
kubectl apply -f argocd/apps/guestbook-project.yaml
```

The imperative way, useful to explore but not to keep:

```bash
argocd app create guestbook-dev \
  --project guestbook \
  --repo https://github.com/TheLearningHubOrg/learn-argocd.git \
  --revision main \
  --path gitops/apps/guestbook/overlays/dev \
  --dest-server https://kubernetes.default.svc \
  --dest-namespace guestbook-dev \
  --sync-policy automated --auto-prune --self-heal \
  --sync-option CreateNamespace=true

argocd app wait guestbook-dev --sync --health --timeout 300
```

The command writes an Application CR, but the CR now exists only in the cluster: if the cluster is lost, so is the definition. The declarative way puts the same object in Git. This is `argocd/apps/guestbook-dev.yaml`:

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: guestbook-dev
  namespace: argocd
  finalizers:
    - resources-finalizer.argocd.argoproj.io
spec:
  project: guestbook
  source:
    repoURL: https://github.com/TheLearningHubOrg/learn-argocd.git
    targetRevision: main
    path: gitops/apps/guestbook/overlays/dev
  destination:
    server: https://kubernetes.default.svc
    namespace: guestbook-dev
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
    syncOptions:
      - CreateNamespace=true
      - PruneLast=true
    managedNamespaceMetadata:
      labels:
        pod-security.kubernetes.io/enforce: restricted
    retry:
      limit: 5
      backoff:
        duration: 10s
        factor: 2
        maxDuration: 3m
  revisionHistoryLimit: 10
```

| Field | Role | What happens at runtime |
| :--- | :--- | :--- |
| `metadata.namespace: argocd` | Where the CR lives | The controller only watches its own namespace unless "apps in any namespace" is enabled (Stage 5). An Application created in `default` is silently ignored. |
| `finalizers: resources-finalizer…` | Cascade delete | Deleting the Application deletes every resource it created. Without it, deleting the app leaves the workload running and unmanaged. |
| `project: guestbook` | Guardrails | Repo, destination and resource kinds are checked against the AppProject before every sync. |
| `source.targetRevision: main` | What to track | A branch is resolved to a commit SHA at each refresh; a tag or SHA pins it. |
| `destination.server` | Target cluster | `https://kubernetes.default.svc` is the cluster Argo CD runs in. Remote clusters are registered as Secrets (Stage 4). |
| `automated.prune` | Delete what Git removed | Without it, resources deleted from Git stay in the cluster and the app shows `OutOfSync`. |
| `automated.selfHeal` | Revert live edits | A `kubectl edit` is undone within seconds of the next comparison. |
| `CreateNamespace=true` + `managedNamespaceMetadata` | Namespace bootstrap | Argo CD creates `guestbook-dev` with the Pod Security label before applying anything into it. |
| `retry` | Transient failures | A failed sync is retried after 10 s, 20 s, 40 s… capped at 3 minutes, five times. |
| `revisionHistoryLimit` | Rollback depth | How many past syncs `argocd app history` keeps. |

The third way is how this repo is meant to be used: bootstrap once, then manage everything through Git. `argocd/bootstrap/root.yaml` is an Application whose source is the `argocd/apps` directory, so it creates the guestbook project and both guestbook Applications (the app-of-apps pattern, Stage 4).

```bash
kubectl apply --server-side -f argocd/config/argocd-cm.yaml
kubectl apply -f argocd/bootstrap/
argocd app list
```

```mermaid
sequenceDiagram
    participant You
    participant K as Kubernetes API
    participant C as application-controller
    participant R as repo-server
    participant G as GitHub
    You->>K: kubectl apply argocd/bootstrap/
    K-->>C: watch event: Application root created
    C->>R: GenerateManifest(repo, main, argocd/apps)
    R->>G: git fetch main
    G-->>R: commit 4f2c…
    R-->>C: AppProject guestbook, Application guestbook-dev, guestbook-prod
    C->>K: apply wave -1 (AppProject), then wave 0 (Applications)
    K-->>C: watch event: Application guestbook-dev created
    C->>R: GenerateManifest(repo, main, overlays/dev)
    R-->>C: 6 objects
    C->>K: create namespace, run PreSync Job, apply, run PostSync Job
    C->>K: write status Synced / Healthy
```

`guestbook-prod` will report `ComparisonError: unable to resolve 'v1.0.0' to a commit SHA` until a `v1.0.0` tag exists in the repo it points at. That is deliberate: prod tracks a release tag. In your fork, run `git tag v1.0.0 && git push origin v1.0.0` and the error clears on the next refresh.

### 1.7 Reading Status: Sync, Health and Operation State

Every Application carries three independent signals. Mixing them up is the most common source of confusion for new users.

| Signal | Field | Values | Answers the question |
| --- | --- | --- | --- |
| Sync status | `.status.sync.status` | `Synced`, `OutOfSync`, `Unknown` | Does the live state match what Git renders? |
| Health status | `.status.health.status` | `Healthy`, `Progressing`, `Degraded`, `Suspended`, `Missing`, `Unknown` | Is what is running actually working? |
| Operation state | `.status.operationState.phase` | `Running`, `Succeeded`, `Failed`, `Error`, `Terminating` | Did the last sync attempt finish, and how? |

An app can be `Synced` and `Degraded` (Git says three replicas, three replicas exist, all crash-looping) or `OutOfSync` and `Healthy` (someone scaled the Deployment by hand; it works but differs from Git). `Unknown` sync status nearly always means the comparison itself failed; look for a `ComparisonError` condition.

```mermaid
stateDiagram-v2
    [*] --> OutOfSync: Application created
    OutOfSync --> Syncing: manual Sync or automated policy
    Syncing --> Synced: every wave applied and healthy
    Syncing --> OutOfSync: operation Failed (retry may follow)
    Synced --> OutOfSync: new commit in Git
    Synced --> OutOfSync: live object edited (drift)
    OutOfSync --> Synced: selfHeal re-applies Git
    Synced --> Unknown: repo unreachable or render error
    Unknown --> OutOfSync: comparison succeeds again
```

Read all three at once:

```bash
argocd app get guestbook-dev
kubectl -n argocd get application guestbook-dev \
  -o jsonpath='{.status.sync.status} {.status.health.status} {.status.operationState.phase}{"\n"}'
kubectl -n argocd get application guestbook-dev -o jsonpath='{.status.conditions}'
```

### 1.8 Pitfalls

| Pitfall | Symptom | Fix |
| --- | --- | --- |
| Installing with plain `kubectl apply` | `The CustomResourceDefinition "applicationsets.argoproj.io" is invalid: metadata.annotations: Too long: may not be more than 262144 bytes` | Use `kubectl apply --server-side --force-conflicts`. |
| Creating the Application before its project | `application references project guestbook which does not exist` | Apply the AppProject first, or give it a lower sync wave in an app of apps. |
| Application CR in the wrong namespace | `kubectl get application` shows it, but nothing ever syncs and no status appears | Put Applications in `argocd`, or enable apps in any namespace (Stage 5). |
| Tracking a tag that does not exist yet | `ComparisonError: unable to resolve 'v1.0.0' to a commit SHA` | Push the tag, or point `targetRevision` at a branch while you set up. |
| Private repo without credentials | `ComparisonError: rpc error: ... authentication required` | Add a repository Secret (2.7) and run `argocd app get --hard-refresh`. |
| CLI through an ingress without HTTP/2 | `rpc error: code = Unavailable desc = ... transport is closing` | Pass `--grpc-web`, or expose the API with HTTP/2 end to end. |
| Expecting `kubectl edit` to stick | Your change disappears seconds later | `selfHeal` is doing its job. Change Git, or remove `selfHeal` while you debug. |
| Leaving the initial admin password in place | `argocd-initial-admin-secret` readable by anyone with Secret access in `argocd` | Rotate with `argocd account update-password`, delete the Secret, then move to SSO and disable `admin`. |
| CLI and server on different minors | `unknown field` errors or flags that are silently ignored | Install the CLI version that `argocd version` reports for the server. |

### 1.9 Best Practices

- **Install from a pinned version, never `stable`**: `stable` moves on every release, so two clusters installed a day apart can differ.
- **Keep Applications in Git, not only in the cluster**: an Application created with `argocd app create` is lost with the cluster.
- **Bootstrap with one hand-applied root object**: everything after it flows through pull requests and is reviewable.
- **Put every app in a named project**: the `default` project allows any repo and any destination.
- **Add the resources finalizer on purpose**: decide per app whether deleting it should delete the workload.
- **Separate "what runs" from "how it is delivered"**: different directories (or repos) for manifests and Argo CD objects keep reviews focused.
- **Read sync and health separately**: alerts on `Degraded` and alerts on `OutOfSync` mean different things and go to different people.

### 1.10 Hands-on Exercise

Fork the repository, point Argo CD at your fork, and push a change that reaches the cluster without running `kubectl apply` on the workload.

1. Replace `https://github.com/TheLearningHubOrg/learn-argocd.git` with your fork's URL in `argocd/bootstrap/*.yaml` and `argocd/apps/*.yaml` (use `grep -rl` to find them), commit and push.
2. Install Argo CD (1.4), then `kubectl apply --server-side -f argocd/config/argocd-cm.yaml` and `kubectl apply -f argocd/bootstrap/`.
3. Edit `gitops/apps/guestbook/overlays/dev/site/index.html` to say `Environment: dev (my fork)`, commit and push.
4. Run `argocd app get guestbook-dev --refresh` until it is `Synced` and `Healthy`, then `kubectl -n guestbook-dev port-forward svc/guestbook 18080:80` and `curl -s localhost:18080`.

Expected output: the page contains `Environment: dev (my fork)`, `argocd app history guestbook-dev` shows a second entry with your commit SHA, and `kubectl -n guestbook-dev get configmap` shows a new `guestbook-site-<hash>` name. The solution is the files as committed in `argocd/` and `gitops/apps/guestbook/overlays/dev/`; `examples/cluster/smoke.sh` performs the same steps automatically.

[Back to top ⤴️](#-table-of-contents)

---

## 2. Stage 2: Applications, Projects & Sync Policies

Stage 1 synced one app with sensible defaults. This stage goes through every decision behind those defaults: what an Application can point at, when and how Argo CD syncs, how an AppProject fences teams in, and how to give Argo CD access to private repositories. It assumes the Stage 1 install. Afterwards you can write Applications for Helm, Kustomize and OCI sources, choose sync policies per environment, and design projects that stop a team from deploying outside its namespaces.

```mermaid
flowchart LR
    subgraph Source["spec.source / spec.sources"]
        Repo["repoURL"] --- Rev["targetRevision"] --- Path["path or chart"]
    end
    subgraph Policy["spec.syncPolicy"]
        Auto["automated<br/>prune / selfHeal"] --- Opts["syncOptions"] --- Retry["retry"]
    end
    subgraph Dest["spec.destination"]
        Server["server or name"] --- NS["namespace"]
    end
    Source --> App(("Application"))
    Policy --> App
    Dest --> App
    Proj["AppProject<br/>allowed repos, destinations, kinds"] -->|"checked before every sync"| App
```

### 2.1 Anatomy of an Application

| Field | Required | What it does | Notes |
| --- | --- | --- | --- |
| `spec.project` | yes | Names the AppProject whose rules apply | `default` exists out of the box and allows everything. |
| `spec.source` | one of `source`, `sources`, `sourceHydrator` | Single repo, revision and path or chart | See 2.2. |
| `spec.sources` | | A list of sources merged into one app | See 2.3. |
| `spec.sourceHydrator` | | Render to a separate branch, then sync from it | See M2. |
| `spec.destination.server` or `.name` | yes | Target cluster, by API URL or by registered name | Use one, not both. `name: in-cluster` equals `server: https://kubernetes.default.svc`. |
| `spec.destination.namespace` | for namespaced objects | Default namespace for objects that do not set one | Objects that hard-code `metadata.namespace` keep theirs. |
| `spec.syncPolicy` | no | Manual or automated sync, options, retry | Omit for manual sync. |
| `spec.ignoreDifferences` | no | Fields to exclude from the diff | See 3.3. |
| `spec.info` | no | Name/value pairs shown in the UI | Runbook links, owning team. |
| `spec.revisionHistoryLimit` | no | Sync history entries to keep (default 10) | Rollback can only go back this far. |
| `metadata.finalizers` | no | `resources-finalizer.argocd.argoproj.io` for cascade delete | Add `/background` to delete without waiting for dependents. |

Destination namespace and hard-coded namespaces interact in a way that surprises people. If a manifest sets `metadata.namespace: monitoring` and the Application targets `guestbook-dev`, the object goes to `monitoring`, and the project must allow `monitoring` too. Kustomize's `namespace:` field (used in this repo's overlays) rewrites every object, which is why the starter manifests never set a namespace themselves.

### 2.2 Source Types: Directory, Kustomize, Helm, OCI and Plugins

The repo-server decides how to render a path by looking at what is in it:

```mermaid
flowchart TD
    Start["path in repo"] --> P{"spec.source.plugin set?"}
    P -->|"yes"| CMP["Config Management Plugin sidecar"]
    P -->|"no"| H{"Chart.yaml present?"}
    H -->|"yes"| Helm["helm template"]
    H -->|"no"| K{"kustomization.yaml present?"}
    K -->|"yes"| Kust["kustomize build"]
    K -->|"no"| Dir["Directory: plain YAML, JSON, Jsonnet"]
```

**Kustomize.** The default for this guide. Argo CD runs its bundled Kustomize (5.8.1 in 3.5). You can override a few things from the Application, but each override is configuration that lives outside the overlay, so use them sparingly:

```yaml
spec:
  source:
    repoURL: https://github.com/TheLearningHubOrg/learn-argocd.git
    targetRevision: main
    path: gitops/apps/guestbook/overlays/dev
    kustomize:
      images:
        - nginxinc/nginx-unprivileged:1.29-alpine-slim   # swap the image tag without editing the overlay
      commonAnnotations:
        team: web
```

**Helm.** Argo CD renders charts with `helm template` and applies the output itself. There is no Helm release object, so `helm list` and `helm rollback` do not see Argo CD apps; history and rollback go through Argo CD instead. Chart hooks are translated: `pre-install` and `pre-upgrade` become `PreSync`, `post-install` and `post-upgrade` become `PostSync`. Template functions that need a live cluster, such as `lookup`, return empty results, because rendering happens in the repo-server without cluster access.

```yaml
spec:
  source:
    repoURL: https://charts.example.com          # a Helm repository
    chart: guestbook
    targetRevision: 2.4.1                        # chart version, never a range
    helm:
      releaseName: guestbook                     # defaults to the Application name
      valueFiles:
        - values-prod.yaml                       # relative to the chart
      valuesObject:                              # inline values as YAML, not a string
        replicaCount: 3
        image:
          tag: 1.29-alpine
      ignoreMissingValueFiles: true
```

Precedence is the same as Helm's: chart defaults, then `valueFiles` in order, then `values`/`valuesObject`, then `parameters` (the `--set` equivalents). Prefer values files in Git over `parameters`, which are easy to set from the UI and easy to forget.

**OCI artifacts.** A source can be an OCI image that contains manifests or a Helm chart. `path` is relative to the artifact root and `targetRevision` is a tag or digest:

```yaml
spec:
  source:
    repoURL: oci://ghcr.io/thelearninghuborg/guestbook-manifests
    targetRevision: 1.4.0
    path: .
```

**Directory.** Plain YAML or JSON files, optionally recursive, with glob filters. Jsonnet files are evaluated too.

```yaml
spec:
  source:
    repoURL: https://github.com/TheLearningHubOrg/learn-argocd.git
    targetRevision: main
    path: argocd/apps
    directory:
      recurse: true
      include: "*.yaml"
      exclude: "{drafts/*,*-test.yaml}"
```

**Plugins.** Anything else (cdk8s, Tanka, a templating script) runs as a Config Management Plugin sidecar on the repo-server. M3 builds one.

| Source | Rendered by | Good for | Watch out for |
| --- | --- | --- | --- |
| Directory | Nothing (files as-is) | Generated manifests, Argo CD objects | No templating; duplicates across environments. |
| Kustomize | Bundled `kustomize build` | Environment overlays on shared bases | Remote bases fetched at render time slow the repo-server. |
| Helm | Bundled `helm template` (Helm 4 in 3.5) | Third-party software, charts you publish | `lookup` returns nothing; hooks remapped; no Helm release history. |
| OCI | Pulled artifact, then one of the above | Immutable, signed bundles from CI | Registry credentials needed for private artifacts. |
| Plugin | Your sidecar | Tools Argo CD does not bundle | You own the image, its security and its performance. |

### 2.3 Multiple Sources

`spec.sources` combines several sources into one Application. The common use is a third-party Helm chart from a chart repository with values files from your own Git repo. A source with `ref` is not rendered; it only provides files that other sources can reference as `$<ref>`:

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: cert-manager
  namespace: argocd
  finalizers:
    - resources-finalizer.argocd.argoproj.io
spec:
  project: platform-addons
  sources:
    - repoURL: https://charts.jetstack.io
      chart: cert-manager
      targetRevision: v1.17.2
      helm:
        valueFiles:
          - $values/addons/cert-manager/values-common.yaml
          - $values/addons/cert-manager/values-prod.yaml
    - repoURL: https://github.com/TheLearningHubOrg/platform-config.git
      targetRevision: main
      ref: values
  destination:
    server: https://kubernetes.default.svc
    namespace: cert-manager
  syncPolicy:
    syncOptions:
      - CreateNamespace=true
```

```mermaid
flowchart LR
    Chart["Helm repo<br/>cert-manager v1.17.2"] --> Render["repo-server<br/>helm template"]
    Values["Git platform-config<br/>ref: values"] -->|"$values/addons/cert-manager/..."| Render
    Render --> Manifests["One manifest set"] --> Ctrl["application-controller<br/>one diff, one sync"]
```

Two rules keep multi-source apps manageable. First, `$values` must start the path and resolves to the root of the referenced repo, not to its `path`. Second, every source has its own revision, so a sync record lists several SHAs; rollback restores all of them together. If the sources do not belong to one release unit, use two Applications.

### 2.4 Sync Policy: Manual, Automated, Prune and Self-Heal

| Setting | Effect | Default | Use it when |
| --- | --- | --- | --- |
| no `automated` block | Argo CD reports `OutOfSync`; a human or API call starts the sync | manual | Production with change approval, first rollout of risky apps |
| `automated: {}` | Syncs when the rendered manifests change (new commit or parameter change) | | Dev and test environments |
| `automated.prune: true` | Deletes live resources that are no longer in Git | `false` | Almost always with `automated`; otherwise deleted files linger |
| `automated.selfHeal: true` | Re-syncs when the live state drifts, not only when Git changes | `false` | When manual edits must not survive |
| `automated.allowEmpty: true` | Allows a sync that prunes everything (the path renders zero objects) | `false` | Rarely; it protects against a broken render wiping an app |
| `automated.enabled: false` | Turns automation off while keeping `prune`/`selfHeal` settings | `true` when the block exists | Pausing auto-sync during an incident (3.1+) |
| `retry.limit` + `backoff` | Retries failed syncs | no retry | Always for automated apps; CRDs and webhooks are often briefly unavailable |

Automated sync attempts each combination of commit SHA and parameters once. If that sync fails and there is no `retry`, Argo CD waits for the next commit: a failed deploy of commit `abc123` is not re-attempted when the cluster recovers. That is the main reason to always set `retry` on automated apps.

```mermaid
flowchart TD
    Cmp["Comparison result"] --> Diff{"OutOfSync?"}
    Diff -->|"no"| Done["Nothing to do"]
    Diff -->|"yes"| A{"automated set and enabled?"}
    A -->|"no"| Wait["Show OutOfSync, wait for a human"]
    A -->|"yes"| Why{"Caused by a new revision?"}
    Why -->|"yes"| Tried{"Already tried this SHA?"}
    Tried -->|"no"| Sync["Start sync"]
    Tried -->|"yes"| Wait
    Why -->|"no, live drift"| SH{"selfHeal: true?"}
    SH -->|"yes"| Sync
    SH -->|"no"| Wait
    Sync --> Win{"Sync window allows it?"}
    Win -->|"no"| Wait
```

This repo uses a different policy per environment, which is the usual pattern:

| App | Policy | Why |
| --- | --- | --- |
| `guestbook-dev` | automated, prune, selfHeal, retry | Fast feedback; dev must always equal `main`. |
| `guestbook-prod` | manual, `targetRevision: v1.0.0` | Promotion is a reviewed change of one line; a human starts the sync. |
| `root` | automated, prune, selfHeal | Argo CD's own objects should never drift from Git. |

### 2.5 Sync Options

Sync options change how resources are applied. Set them for the whole app in `spec.syncPolicy.syncOptions`, or for one resource with the `argocd.argoproj.io/sync-options` annotation (comma-separated).

| Option | Scope | What it does | When to use it |
| --- | --- | --- | --- |
| `CreateNamespace=true` | app | Creates the destination namespace, with `managedNamespaceMetadata` labels and annotations | Namespaces owned by the app |
| `PruneLast=true` | app or resource | Prunes after all waves are applied and healthy | Avoid deleting the old thing before the new one works |
| `ApplyOutOfSyncOnly=true` | app | Applies only resources that differ | Apps with thousands of objects; faster syncs, less API load |
| `ServerSideApply=true` | app or resource | Uses Kubernetes server-side apply and field ownership | Large CRDs, fields owned by other controllers, Argo CD managing itself |
| `Replace=true` | app or resource | `kubectl replace` / `create` instead of apply | Objects too big for apply; destructive, use rarely |
| `Force=true` | resource, with `Replace=true` | Delete and recreate | Immutable fields such as a Job's template |
| `Validate=false` | app or resource | Skips client-side schema validation | Objects with fields the schema does not know (rare) |
| `SkipDryRunOnMissingResource=true` | app or resource | Skips the dry run when the CRD is not installed yet | A CR and its CRD in the same sync |
| `Prune=false` | resource | Never prune this object | PVCs, anything holding data |
| `Prune=confirm` | resource | Prune only after someone confirms in the UI or CLI | Objects that are expensive to recreate |
| `Delete=false` | resource | Keep the object when the Application is deleted | Shared namespaces, CRDs |
| `PrunePropagationPolicy=foreground` | app | Deletion propagation for pruned objects (`foreground`, `background`, `orphan`) | Wait for dependents to go first |
| `FailOnSharedResource=true` | app | Fail the sync if another app already manages a resource | Multi-team clusters |
| `RespectIgnoreDifferences=true` | app | Do not overwrite fields listed in `ignoreDifferences` during sync | Fields owned by an HPA or a mutating webhook |

Resource-level example, protecting a PVC and a CRD:

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: guestbook-data
  annotations:
    argocd.argoproj.io/sync-options: Prune=false,Delete=false
spec:
  accessModes: ["ReadWriteOnce"]
  resources:
    requests:
      storage: 1Gi
```

### 2.6 AppProjects as Guardrails

An AppProject answers four questions for every Application in it: which sources it may use, where it may deploy, which kinds it may create, and when it may sync. Argo CD checks these before every sync and refuses violations with a condition such as `InvalidSpecError: application repo ... is not permitted in project`. This is `argocd/apps/guestbook-project.yaml`:

```yaml
apiVersion: argoproj.io/v1alpha1
kind: AppProject
metadata:
  name: guestbook
  namespace: argocd
  annotations:
    argocd.argoproj.io/sync-wave: "-1"
spec:
  description: Guestbook web app, dev and prod
  sourceRepos:
    - https://github.com/TheLearningHubOrg/learn-argocd.git
  destinations:
    - server: https://kubernetes.default.svc
      namespace: guestbook-dev
    - server: https://kubernetes.default.svc
      namespace: guestbook-prod
  clusterResourceWhitelist:
    - group: ""
      kind: Namespace
  namespaceResourceBlacklist:
    - group: ""
      kind: ResourceQuota
    - group: ""
      kind: LimitRange
  roles:
    - name: ci-readonly
      description: Lets a CI token read app status, nothing else
      policies:
        - p, proj:guestbook:ci-readonly, applications, get, guestbook/*, allow
  syncWindows:
    - kind: deny
      schedule: "0 16 * * 5"
      duration: 64h
      timeZone: UTC
      applications:
        - guestbook-prod
      manualSync: false
```

| Field | Role | What happens at runtime |
| :--- | :--- | :--- |
| `sourceRepos` | Allowed repo URLs; globs allowed, `!` negates | An Application pointing at a fork is rejected before rendering. |
| `destinations` | Allowed server + namespace pairs; globs allowed | `namespace: guestbook-*` would also allow `guestbook-anything`; listing both keeps it exact. |
| `clusterResourceWhitelist` | Cluster-scoped kinds the project may create | Empty means none. `Namespace` is needed here because `CreateNamespace=true` creates one. |
| `namespaceResourceBlacklist` | Namespaced kinds it may not create | Quotas stay with the platform team; a sync that includes one fails. |
| `roles` | Project-scoped RBAC and JWT tokens | `argocd proj role create-token guestbook ci-readonly` issues a token that can only read guestbook apps. |
| `syncWindows` | Time-based allow and deny rules | From Friday 16:00 UTC for 64 hours, `guestbook-prod` cannot sync, even by hand (`manualSync: false`). |

Sync window rules: if a project has any `allow` window, apps it matches may only sync inside an allow window; a `deny` window always wins where they overlap; `manualSync: true` lets humans sync during a deny window while still blocking automation. Check what is active with `argocd proj windows list guestbook`, and for a real emergency enable manual sync on a window by its ID with `argocd proj windows enable-manual-sync guestbook <id>`, then revert it in Git afterwards.

```mermaid
flowchart TD
    Sync["Sync requested for guestbook-prod"] --> R{"repoURL in sourceRepos?"}
    R -->|"no"| X1["Refused: repo not permitted"]
    R -->|"yes"| D{"server + namespace in destinations?"}
    D -->|"no"| X2["Refused: destination not permitted"]
    D -->|"yes"| K{"every kind allowed by white and black lists?"}
    K -->|"no"| X3["Sync fails: resource kind not permitted"]
    K -->|"yes"| W{"inside a deny window?"}
    W -->|"yes"| X4["Blocked until the window closes"]
    W -->|"no"| OK["Sync proceeds"]
```

The `default` project allows any repo, any destination and any kind. Anything that can create an Application in it can deploy anywhere the controller can reach. Lock it down so mistakes fail loudly:

```yaml
apiVersion: argoproj.io/v1alpha1
kind: AppProject
metadata:
  name: default
  namespace: argocd
spec:
  sourceRepos: []
  destinations: []
  clusterResourceWhitelist: []
  namespaceResourceWhitelist: []
```

`examples/03-project-policy/policy.sh` checks every Application in the repo against its project and the house rules (no `default` project, cascade finalizer present, no `HEAD`, no automated prod), then proves each rule fires on a deliberately broken copy of `guestbook-dev`:

```text
== 03-project-policy/policy.sh
  ok   found the root app and both guestbook apps
  ok   every Application in the repo passes
  ok   an app in the default project is rejected
  ok   an app in an unknown project is rejected
  ok   a repo outside sourceRepos is rejected
  ok   a namespace outside the project's destinations is rejected
  ok   an app without the cascade finalizer is flagged
  ok   an omitted targetRevision (it defaults to HEAD) is flagged
  ok   automated sync into prod is flagged
  9 passed, 0 failed
```

The destination rule in `policy.jq` turns each project glob into a regular expression, the same matching Argo CD does:

```jq
def glob_match($pattern; $value):
  ($value // "") | test("^" + ($pattern | gsub("\\."; "\\.") | gsub("\\*"; ".*")) + "$");
```

### 2.7 Repositories and Credentials

Public repos need no configuration. Private ones need a Secret in the `argocd` namespace with the label `argocd.argoproj.io/secret-type`. Since 3.0, repositories can no longer be configured in `argocd-cm`.

```yaml
# One repository, HTTPS with a token.
apiVersion: v1
kind: Secret
metadata:
  name: repo-guestbook
  namespace: argocd
  labels:
    argocd.argoproj.io/secret-type: repository
stringData:
  type: git
  url: https://github.com/TheLearningHubOrg/learn-argocd.git
  username: argocd
  password: <fine-grained read-only token>
---
# A credential template: applies to every repo whose URL starts with this prefix.
apiVersion: v1
kind: Secret
metadata:
  name: creds-thelearninghuborg
  namespace: argocd
  labels:
    argocd.argoproj.io/secret-type: repo-creds
stringData:
  type: git
  url: https://github.com/TheLearningHubOrg
  githubAppID: "123456"
  githubAppInstallationID: "7890123"
  githubAppPrivateKey: |
    -----BEGIN RSA PRIVATE KEY-----
    ...
    -----END RSA PRIVATE KEY-----
```

| Method | Keys | Pros | Cons |
| --- | --- | --- | --- |
| HTTPS token | `username`, `password` | Simple | Personal tokens leave with the person; rotate manually |
| SSH deploy key | `sshPrivateKey` | Scoped to one repo, read-only | One key per repo; host keys must be in `argocd-ssh-known-hosts-cm` |
| GitHub App | `githubAppID`, `githubAppInstallationID`, `githubAppPrivateKey` | Short-lived tokens, org-wide, not tied to a person | GitHub only; app setup |
| Cloud workload identity | provider-specific keys | No long-lived secret at all | Provider-specific setup |
| Project-scoped repo | add `project: guestbook` | Teams register their own repos for their project only | Requires RBAC for `repositories` in that project |

These Secrets hold credentials, so they never go into Git as plain YAML. Create them with `argocd repo add`, or manage them with External Secrets or Sealed Secrets (Stage 5). Check connectivity with `argocd repo list`, which shows a `CONNECTION STATUS` for each.

### 2.8 Validating Manifests Before Argo CD Sees Them

Argo CD reports a broken manifest only after you push: the app turns `Unknown` with a `ComparisonError`, or the sync fails halfway. Catch most of these in CI instead. `examples/02-validate/validate.sh` renders both overlays and validates the output and every Argo CD manifest with `kubeconform` in strict mode, using Kubernetes schemas and the published schemas for Argo CD's CRDs:

```bash
kubeconform -strict -summary -kubernetes-version 1.36.0 \
  -schema-location default \
  -schema-location 'https://raw.githubusercontent.com/datreeio/CRDs-catalog/main/{{.Group}}/{{.ResourceKind}}_{{.ResourceAPIVersion}}.json' \
  argocd/apps/guestbook-dev.yaml
```

Strict mode rejects fields the schema does not define. That catches the typo that most often makes an Application silently misbehave:

```text
Application guestbook-dev is invalid: ... at '/spec/syncPolicy/automated':
  additional properties 'selfheal' not allowed
Summary: 1 resource found in 1 file - Valid: 0, Invalid: 1, Errors: 0, Skipped: 0
```

Validation layers, from cheapest to most faithful:

| Check | Catches | Needs |
| --- | --- | --- |
| `kubectl kustomize` / `helm template` | Render errors, missing files | The tools |
| `kubeconform -strict` | Wrong types, unknown fields, missing required fields | Schemas (network or a local copy) |
| Policy checks (`policy.jq`, Conftest, Kyverno CLI) | House rules: projects, finalizers, labels, security contexts | Your rules |
| `argocd app diff <app> --local <path>` | What would change in the live cluster | Access to a running Argo CD |
| `kubectl apply --dry-run=server` | Admission webhooks, quotas | Access to the target cluster |

`argocd app diff` exits with status 1 when there is a difference, which makes it usable as a pull-request check that posts the diff as a comment. Add `--server-side-generate` to render with the repo-server's tools and plugins instead of your local ones.

### 2.9 The Everyday CLI: Diff, Sync, History and Rollback

```bash
argocd app list -p guestbook                       # apps in one project
argocd app get guestbook-dev --refresh             # re-read Git, then show status and resources
argocd app diff guestbook-dev                      # live vs desired, as a unified diff
argocd app manifests guestbook-dev --source git    # what Git renders
argocd app manifests guestbook-dev --source live   # what is running
argocd app sync guestbook-prod --dry-run           # show what a sync would do
argocd app sync guestbook-prod --prune             # sync and delete removed resources
argocd app sync guestbook-prod --resource apps:Deployment:guestbook   # selective sync, one resource
argocd app wait guestbook-prod --health --timeout 300
argocd app history guestbook-prod                  # ID, date, revision of each sync
argocd app rollback guestbook-prod 3               # re-apply the manifests of history ID 3
argocd app terminate-op guestbook-prod             # stop a running sync
argocd app set guestbook-dev --sync-policy none    # turn auto-sync off
```

Two rules about rollback. It is refused while automated sync is on, because the next comparison would immediately sync forward again; disable automation first, roll back, then fix Git. And a rollback is not a Git revert: the app now runs an old revision while Git still says the new one, so it shows `OutOfSync` until Git catches up. The GitOps way to roll back is `git revert` and a normal sync.

Selective sync applies only the named resources and does not run hooks. Use it to unblock one object, not as a routine deploy method.

### 2.10 Pitfalls

| Pitfall | Symptom | Fix |
| --- | --- | --- |
| Typo in a sync policy field (`selfheal`, `syncOption`) | App never self-heals or never creates its namespace; no error anywhere | Validate Argo CD manifests with `kubeconform -strict` in CI (2.8). |
| Automated sync without `retry` | One failed sync and the app stays `OutOfSync` until the next commit | Add `retry` with backoff to every automated app. |
| `prune` left off | Deleted manifests keep running; app shows `OutOfSync` with resources marked "requires pruning" | Set `automated.prune: true`, or sync with `--prune`. |
| Helm chart using `lookup` | Rendered output differs from `helm install`; values computed from live objects are empty | Move the logic into values, or use a plugin that has cluster access. |
| Values file path wrong in a multi-source app | `Error: open .../values-prod.yaml: no such file or directory` | `$values` is the repo root, not its `path`. |
| Hard-coded `metadata.namespace` outside the project | `namespace monitoring is not permitted in project guestbook` | Remove the namespace from the manifest, or add the destination to the project. |
| Rolling back with auto-sync on | `rollback cannot be initiated when auto-sync is enabled` | `argocd app set <app> --sync-policy none`, roll back, then fix Git and re-enable. |
| `Replace=true` on a whole app | Every sync deletes and recreates objects; brief outages and lost status | Scope `Replace=true` to the one resource that needs it. |
| Sync window set to block prod but prod is manual-only | Window appears to do nothing; humans still sync | A deny window blocks manual syncs only with `manualSync: false`. |
| Credentials committed as plain Secrets | Token visible in Git history | Revoke it, then use External Secrets or Sealed Secrets (Stage 5). |

### 2.11 Best Practices

- **One Application per deployable unit and environment**: it gives each its own sync status, history and policy.
- **Pin `targetRevision` in production to a tag or SHA**: branches move without review of the prod change itself.
- **Always pair `automated` with `prune` and `retry`**: without them, automated sync leaves stale objects and gives up after one failure.
- **Keep overrides in Git, not in Application parameters**: parameters set from the UI are invisible to code review.
- **Use `valuesObject` instead of the `values` string**: it is validated as YAML and diffs cleanly.
- **Lock down the `default` project**: a typo in `spec.project` then fails instead of deploying with no guardrails.
- **List destination namespaces exactly**: globs such as `team-*` grow silently as namespaces are created.
- **Protect data with `Prune=false,Delete=false`**: PVCs and CRDs should survive a refactor of the app that created them.
- **Validate in CI with strict schemas and a policy check**: cheaper than a failed sync and visible in the pull request.

### 2.12 Hands-on Exercise

Add a staging environment and protect it with the project.

1. Copy `gitops/apps/guestbook/overlays/dev` to `overlays/staging`, set `namespace: guestbook-staging`, two replicas, and `Environment: staging` in `site/index.html`.
2. Create `argocd/apps/guestbook-staging.yaml`: automated with prune and retry, but no `selfHeal`.
3. Rebuild and run the checks (`docker build -t learn-argocd . && docker run --rm learn-argocd`). `03-project-policy/policy.sh` fails with `guestbook-staging: destination guestbook-staging is not allowed by project guestbook`. The checks that count apps (`02-validate`, `03-project-policy`, `04-sync-order`) fail too, because they pin the exact set of manifests; update their expected values.
4. Add the destination to `argocd/apps/guestbook-project.yaml` and run the checks again.

Expected output: all checks pass, and after you push, `argocd app list -p guestbook` shows three apps, with `guestbook-staging` `Synced` and `Healthy`. Then scale its Deployment by hand and confirm it stays at your value, because `selfHeal` is off. The pattern to follow is `argocd/apps/guestbook-dev.yaml` and `gitops/apps/guestbook/overlays/dev/`.

[Back to top ⤴️](#-table-of-contents)

---

## 3. Stage 3: Reconciliation Internals: Diffing, Waves, Hooks & Health

This stage opens up the application controller: how often it looks at Git, how it renders and caches manifests, how it decides that something differs, the order in which it applies resources, and how it decides that what it applied is healthy. Stage 2 is the prerequisite. Afterwards you can explain any `OutOfSync` or `Progressing` state from first principles, order a migration before a rollout, silence false diffs safely, and write and test a health check for your own CRDs.

```mermaid
flowchart LR
    T["Trigger<br/>timer, webhook, watch event"] --> Q["App refresh queue"]
    Q --> G["Resolve revision<br/>branch to SHA"]
    G --> M["Get manifests<br/>Redis cache or repo-server"]
    M --> D["Diff<br/>desired vs live cache"]
    D --> H["Assess health<br/>built-in or Lua"]
    H --> S["Write status<br/>sync, health, conditions"]
    S --> A{"Auto-sync<br/>needed?"}
    A -->|"yes"| O["Operation queue<br/>phases, waves, hooks"]
    O --> K[("Kubernetes API")]
    K -->|"watch events"| Q
```

### 3.1 The Reconciliation Loop

The application controller keeps two work queues. The **refresh queue** recomputes an app's status (render, diff, health). The **operation queue** runs syncs. Separate worker pools serve them (`controller.status.processors`, default 20, and `controller.operation.processors`, default 10, in `argocd-cmd-params-cm`), so a long sync does not stop other apps from being compared.

An app enters the refresh queue for four reasons:

| Trigger | When | Cost |
| --- | --- | --- |
| Periodic refresh | Every `timeout.reconciliation` (default 120 s) plus up to `timeout.reconciliation.jitter` (default 60 s) | Resolves the branch; re-renders only if the SHA changed |
| Git webhook | A push event reaches `argocd-server` at `/api/webhook` | Refreshes only apps whose repo (and, with `manifest-generate-paths`, whose paths) changed |
| Watch event | Any watched object owned by the app changes in the cluster | Re-diffs from the in-memory cache; no Git access |
| Manual | `argocd app get --refresh` (normal) or `--hard-refresh`, or the UI's Refresh button | Hard refresh also discards cached manifests |

```mermaid
sequenceDiagram
    participant W as Timer or webhook
    participant C as application-controller
    participant R as repo-server
    participant X as Redis
    participant K as Cluster cache (watches)
    W->>C: refresh guestbook-dev
    C->>R: resolve main to a SHA (git ls-remote)
    R-->>C: 9b1e…
    C->>X: manifests for (9b1e…, source settings)?
    alt cache hit
        X-->>C: cached manifests
    else cache miss
        C->>R: GenerateManifest
        R-->>C: manifests (and stores them in Redis)
    end
    C->>K: live objects for this app
    K-->>C: objects from the in-memory cache
    C->>C: diff and health
    C-->>C: OutOfSync and automated? enqueue operation
```

The controller does not poll the cluster. At start-up it lists and watches every resource type in each destination cluster and keeps the objects in memory, so diffs cost CPU and memory, not API calls. That is why the controller's memory grows with the number of objects in the clusters it manages, not with the number of Applications, and why `resource.exclusions` matters: since 3.0 the defaults exclude high-churn kinds nobody deploys from Git, such as `Endpoints`, `EndpointSlice`, `Lease` and the authorization review and CSR objects.

Lowering `timeout.reconciliation` to get faster deploys is the wrong lever: it multiplies `ls-remote` calls against your Git host across every app. Configure webhooks and raise the timeout instead. Changing the value requires a restart of the controller and the repo-server.

### 3.2 Manifest Generation and the Repo-Server Cache

Rendering is the expensive step. For a cache miss the repo-server fetches the repo (one checkout per repo, locked while in use), runs Kustomize, Helm or a plugin, and returns plain manifests. The result is cached in Redis under a key built from the resolved commit SHA and every source setting that affects output (path, Helm values, Kustomize overrides, plugin env). Entries expire after 24 hours by default.

```mermaid
flowchart TD
    Req["GenerateManifest(repo, SHA, path, settings)"] --> Key{"Redis has key<br/>SHA + settings?"}
    Key -->|"yes"| Hit["Return cached manifests"]
    Key -->|"no"| MGP{"manifest-generate-paths set<br/>and no file under them changed<br/>since a cached SHA?"}
    MGP -->|"yes"| Reuse["Reuse manifests of the earlier SHA"]
    MGP -->|"no"| Lock["Lock repo checkout"]
    Lock --> Fetch["git fetch + checkout SHA"]
    Fetch --> Tool["kustomize build / helm template / plugin"]
    Tool --> Store["Store in Redis"] --> Hit
```

In a monorepo every commit changes the SHA, so without help every app re-renders on every push. The `argocd.argoproj.io/manifest-generate-paths` annotation tells Argo CD which paths an app depends on. Webhook refreshes skip apps whose paths did not change, and manifests are reused across commits that did not touch them:

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: guestbook-dev
  namespace: argocd
  annotations:
    # "." is the app's own source path; add every directory it pulls from.
    argocd.argoproj.io/manifest-generate-paths: .;../../base
spec:
  project: guestbook
  source:
    repoURL: https://github.com/TheLearningHubOrg/learn-argocd.git
    targetRevision: main
    path: gitops/apps/guestbook/overlays/dev
  destination:
    server: https://kubernetes.default.svc
    namespace: guestbook-dev
```

List every path the render reads. Here the dev overlay pulls in `../../base`; leaving it out means a change to the base never reaches dev until something else forces a refresh.

What the repo-server does with your source, by tool:

| Tool | Command it runs (simplified) | Inputs that change the cache key |
| --- | --- | --- |
| Directory | read files, evaluate Jsonnet | `recurse`, `include`, `exclude`, Jsonnet vars |
| Kustomize | `kustomize build <path>` with Application overrides applied to a temporary kustomization | `images`, `namePrefix`, `patches`, Kustomize version |
| Helm | `helm template <release> <chart> --namespace <ns> --kube-version <v> --api-versions ... -f <valueFiles>` | values, value files, release name, cluster version and APIs |
| Plugin | your `generate` command in the sidecar | plugin name, env and parameters |

Note the Helm row: the cluster's Kubernetes version and API list are inputs, so the same chart can render differently for two clusters. `Capabilities.APIVersions.Has` checks in charts work, `lookup` does not.

### 3.3 Diffing: How Argo CD Decides Something Is OutOfSync

A naive comparison of Git manifests with live objects would always differ: the API server adds defaults (`strategy`, `terminationGracePeriodSeconds`), controllers write `status`, admission webhooks inject sidecars. Argo CD normalizes both sides first and then compares only what you own.

| Strategy | How it works | Strengths | Weaknesses |
| --- | --- | --- | --- |
| Three-way diff (default with client-side apply) | Compares desired, live, and the `last-applied-configuration` annotation to tell your fields from server-added ones | Fast; no API calls | Misses defaults the server adds to your own fields; noisy with webhooks |
| Structured merge diff (with `ServerSideApply=true`) | Uses `managedFields` to know which fields Argo CD's field manager owns | Correct ownership when several controllers write one object | Needs SSA on the resource |
| Server-side diff | Sends a server-side apply dry run and diffs the API server's predicted result | Includes defaulting and, optionally, mutating webhooks; the most faithful | One dry-run API call per resource per refresh |

Enable server-side diff for one app with an annotation, or for all apps with `controller.diff.server.side: "true"` in `argocd-cmd-params-cm`:

```yaml
metadata:
  annotations:
    argocd.argoproj.io/compare-options: ServerSideDiff=true
    # Add IncludeMutationWebhook=true (comma-separated) to also apply mutating
    # webhooks in the dry run, e.g. when a sidecar injector edits your pods.
```

When a field is legitimately owned by something else, exclude it instead of fighting it. The classic case is an HPA changing `spec.replicas`:

```yaml
spec:
  ignoreDifferences:
    - group: apps
      kind: Deployment
      name: guestbook
      jsonPointers:
        - /spec/replicas
    - group: admissionregistration.k8s.io
      kind: MutatingWebhookConfiguration
      jqPathExpressions:
        - .webhooks[]?.clientConfig.caBundle    # injected by cert-manager
    - group: "*"
      kind: "*"
      managedFieldsManagers:
        - kube-controller-manager               # anything this manager owns
  syncPolicy:
    syncOptions:
      - RespectIgnoreDifferences=true            # and do not overwrite it on sync
```

| Method | Matches | Use for |
| --- | --- | --- |
| `jsonPointers` | One exact path (RFC 6901, `/` separated) | Simple scalar fields such as `/spec/replicas` |
| `jqPathExpressions` | Any path a jq expression yields, including inside arrays | Fields in list items, such as webhook `caBundle` |
| `managedFieldsManagers` | Every field owned by a named field manager | Fields an operator or controller owns |
| `resource.customizations.ignoreDifferences.<group_kind>` in `argocd-cm` | The same, for every app | Cluster-wide noise |

Without `RespectIgnoreDifferences=true`, an ignored field is hidden from the diff but still reset on the next sync of that resource. With it, the sync leaves the live value alone.

Two more knobs exist for objects that should not count at all. `argocd.argoproj.io/compare-options: IgnoreExtraneous` on a live object that is not in Git (for example a ConfigMap a controller generates and labels as yours) keeps it from making the app `OutOfSync`. And since 3.0, `status` fields are ignored in every diff by default.

To see exactly what Argo CD thinks differs, use the CLI rather than the UI summary:

```bash
argocd app diff guestbook-dev                     # normalized diff, as Argo CD computes it
argocd app diff guestbook-dev --server-side-diff  # predicted by the API server (3.2+)
argocd app get guestbook-dev --show-operation -o json | jq '.status.resources[] | select(.status != "Synced")'
```

### 3.4 Sync Phases, Waves and Kind Order

A sync is not one `kubectl apply`. Argo CD sorts every resource, then applies them in steps, waiting between steps until what it just applied is healthy. The sort keys, in order:

1. **Phase**: `PreSync`, `Sync`, `PostSync` (plus `SyncFail` only when the sync fails). Ordinary resources are in `Sync`; hooks name their phase.
2. **Wave**: the integer in `argocd.argoproj.io/sync-wave`, default 0, negatives allowed. Lower first.
3. **Kind**: a fixed order that puts namespaces, quotas, service accounts, secrets and config maps before workloads, and custom resources last.
4. **Name**: alphabetical, as a tie-breaker.

Then Argo CD finds the first phase and wave that contains anything out of sync or unhealthy, applies it, waits for every resource in it to be healthy, pauses (`ARGOCD_SYNC_WAVE_DELAY`, 2 s by default, so other controllers can react), and moves on. A resource that never becomes healthy blocks every later wave, and the operation eventually fails or runs until you terminate it.

```mermaid
flowchart LR
    subgraph Pre["PreSync"]
        P0["wave 0<br/>Job guestbook-migrate"]
    end
    subgraph Sync["Sync"]
        S0["wave 0<br/>ServiceAccount, ConfigMap, Service"] --> S1["wave 1<br/>Deployment"]
    end
    subgraph Post["PostSync"]
        Q0["wave 0<br/>Job guestbook-smoke-test"]
    end
    Pre -->|"all hooks Succeeded"| Sync
    Sync -->|"every resource Healthy"| Post
    Sync -.->|"any failure"| Fail["SyncFail hooks"]
```

`examples/04-sync-order/order.sh` reproduces this ordering for the guestbook overlays from the annotations alone, so you can check a reordering before you push it. Its model, in `sync-order.jq`:

```jq
map({phase: (.metadata.annotations["argocd.argoproj.io/hook"] // "Sync"),
     p: phase_rank, w: wave, k: kind_rank, kind, name: display_name})
| sort_by(.p, .w, .k, .name)
| .[]
| "\(.phase) \(.w) \(.kind)/\(.name)"
```

For the prod overlay it prints the order Argo CD uses:

```text
PreSync 0 Job/guestbook-migrate
Sync 0 PodDisruptionBudget/guestbook
Sync 0 ServiceAccount/guestbook
Sync 0 ConfigMap/guestbook-site-<hash>
Sync 0 Service/guestbook
Sync 1 Deployment/guestbook
PostSync 0 Job/guestbook-smoke-test
```

| Line / API | Role | What happens at runtime |
| :--- | :--- | :--- |
| `PreSync 0 Job/guestbook-migrate` | Hook in its own phase | Runs and must succeed before anything in `Sync` is touched. A failed migration stops the rollout. |
| `Sync 0 PodDisruptionBudget` | Kind order within wave 0 | The PDB exists before any new pod it protects. |
| `Sync 0 ConfigMap/guestbook-site-<hash>` | Kind order | The new hashed ConfigMap exists before the Deployment that mounts it. |
| `Sync 1 Deployment/guestbook` | `sync-wave: "1"` | Applied only after wave 0 is healthy; Argo CD then waits for the rollout to finish. |
| `PostSync 0 Job/guestbook-smoke-test` | Hook after a healthy sync | Runs only when every Sync-phase resource is `Healthy`. If it fails, the operation is `Failed` even though the pods are running. |

The kind order already puts a Service before a Deployment, so why the wave? The wave adds a wait: without it, the Deployment is applied in the same step as the ConfigMap and Service, and nothing waits for them to be healthy first. Waves express dependencies on health; kind order only expresses apply order.

Three details that changed in 3.3: namespaces and CRDs are created before the `PreSync` phase, so hooks can run in a namespace the sync creates; pruning runs in reverse wave order (higher waves are deleted first), so a Deployment in wave 1 is removed before the ConfigMap in wave 0 it depends on; and `PreDelete` hooks were added (see 3.5).

Waves also order Applications in an app of apps. In this repo the guestbook AppProject is in wave -1 and the two Applications are in wave 0, so the project exists before anything references it. For the parent to wait on a child Application's health (rather than only its creation), Argo CD needs a health check for the `Application` kind; section 3.6 adds one.

### 3.5 Resource Hooks in Depth

A hook is any resource with the `argocd.argoproj.io/hook` annotation. Hooks are usually Jobs, but a Pod, an Argo Workflow or any object with a health check works.

| Hook | Runs | Typical use |
| --- | --- | --- |
| `PreSync` | Before the Sync phase | Database migrations, backups, pre-flight checks |
| `Sync` | With the Sync phase, after PreSync succeeded | Work that must happen alongside the rollout |
| `PostSync` | After every Sync resource is Healthy | Smoke tests, cache warm-up, notifications |
| `SyncFail` | When the sync fails | Clean-up, alerting, rolling a migration back |
| `PreDelete` | When the Application is deleted, before its resources (3.3+) | Draining, deregistering from external systems |
| `PostDelete` | After all resources are deleted (2.10+) | Removing external resources, DNS records |
| `Skip` | Never applied | Keep a manifest in the render without deploying it |

The PreSync hook in this repo, `gitops/apps/guestbook/base/presync-migrate.yaml`:

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: guestbook-migrate
  annotations:
    argocd.argoproj.io/hook: PreSync
    argocd.argoproj.io/hook-delete-policy: BeforeHookCreation,HookSucceeded
spec:
  backoffLimit: 1
  activeDeadlineSeconds: 120
  template:
    spec:
      restartPolicy: Never
      automountServiceAccountToken: false
      securityContext:
        runAsNonRoot: true
        runAsUser: 65534
        seccompProfile:
          type: RuntimeDefault
      containers:
        - name: migrate
          image: busybox:1.37
          command: ["sh", "-c", "echo 'applying schema migration 0002_add_signatures'; sleep 2; echo done"]
          resources:
            requests:
              cpu: 10m
              memory: 16Mi
            limits:
              memory: 32Mi
          securityContext:
            allowPrivilegeEscalation: false
            readOnlyRootFilesystem: true
            capabilities:
              drop:
                - ALL
```

| Line / API | Role | What happens at runtime |
| :--- | :--- | :--- |
| `hook: PreSync` | Phase | Taken out of the normal apply and run first, on every sync. |
| `hook-delete-policy: BeforeHookCreation` | Clean-up before | The previous run's Job is deleted before a new one is created. A Job's pod template is immutable, so re-applying a Job with the same name would otherwise fail. |
| `HookSucceeded` | Clean-up after | Deleted once the sync succeeds. A failed Job is kept so you can read its logs. |
| `backoffLimit: 1`, `activeDeadlineSeconds: 120` | Bounded runtime | A hung migration fails the sync within two minutes instead of blocking it indefinitely. |
| `securityContext` block | Pod Security `restricted` | The namespace is created with `enforce: restricted`, so a hook without these fields is rejected at admission. |

Delete policies:

| Policy | Deletes the hook | Combine with |
| --- | --- | --- |
| `BeforeHookCreation` | When the next sync is about to create it again (the default when no policy is set) | A fixed `metadata.name` |
| `HookSucceeded` | After the sync succeeds | `BeforeHookCreation`, so a failed run is still cleaned up next time |
| `HookFailed` | After the hook fails | Rarely: you lose the evidence |

Use `metadata.name` with `BeforeHookCreation`, or `metadata.generateName` to keep one object per run. Kustomize requires `name`, which is why this repo uses fixed names. With `generateName`, every sync creates a new Job and nothing cleans up old ones unless you also set `HookSucceeded` or a `ttlSecondsAfterFinished`.

Hooks run on every sync, including a sync that changes nothing in your workload, so they must be idempotent: a migration tool that records applied migrations is fine, a script that blindly inserts rows is not. Hooks do not run during a selective sync (`--resource`). Helm chart hooks are converted to Argo CD hooks, but the conversion follows Argo CD's phases: a Helm `pre-upgrade` hook becomes `PreSync` and runs on every sync, not only on upgrades.

### 3.6 Health Assessment and Custom Lua Checks

Health is computed per resource and rolled up to the app: the app takes the worst status among its resources (`Degraded` beats `Progressing` beats `Healthy`). Since 3.4 the app is `Missing` only when every resource is missing; a partially missing app shows the health of what exists, and the missing parts show up as `OutOfSync`.

| Kind | Healthy when | Progressing when | Degraded when |
| --- | --- | --- | --- |
| Deployment | Observed generation current, all replicas updated and available | Rollout in progress | Progress deadline exceeded |
| StatefulSet, DaemonSet | All pods updated and ready | Rolling update in progress | Pods failing (by status) |
| Pod | Running and ready, or Succeeded | Pending or not ready | Failed, or crash-looping |
| Job | Completed | Running | Failed |
| CronJob (3.2+) | Last job succeeded, or a job is active | | Last job failed |
| Service `type: LoadBalancer`, Ingress | An address is assigned | Waiting for an address | |
| PersistentVolumeClaim | Bound | Pending | Lost |
| Custom resource without a check | Exists | | |

The last row is the trap. A CR from an operator you run (a database, a certificate, a cloud resource) is `Healthy` the moment it exists, so a sync wave that depends on it does not wait for it to be ready. Argo CD ships Lua checks for many popular CRDs; for your own, write one in `argocd-cm` under `resource.customizations.health.<group>_<kind>`. The script receives the live object as `obj` and returns a table with `status` and `message`. From `argocd/config/argocd-cm.yaml`:

```lua
local hs = { status = "Progressing", message = "Waiting for the operator to report status" }
if obj.status == nil or obj.status.conditions == nil then
  return hs
end
local gen = obj.metadata.generation
local seen = obj.status.observedGeneration
if gen ~= nil and seen ~= nil and seen < gen then
  hs.message = "Operator has not observed generation " .. gen .. " yet"
  return hs
end
for _, c in ipairs(obj.status.conditions) do
  if c.type == "Ready" then
    if c.status == "True" then
      hs.status = "Healthy"
      hs.message = c.message or "Ready"
    elseif c.reason == "ProvisioningFailed" then
      hs.status = "Degraded"
      hs.message = c.message or c.reason
    else
      hs.message = c.message or "Not ready yet"
    end
    return hs
  end
end
return hs
```

| Line / API | Role | What happens at runtime |
| :--- | :--- | :--- |
| Default `Progressing` | Safe starting state | Until the operator writes status, later waves wait. |
| `observedGeneration < generation` | Staleness check | Right after a spec change, the old `Ready=True` describes the previous spec; treat it as not ready yet. |
| `Ready=True` | Success | `Healthy`; the next wave may start. |
| `reason == "ProvisioningFailed"` | Terminal failure | `Degraded`; the sync stops and alerts on `Degraded` fire. |
| Other `Ready=False` | Transient | Stays `Progressing` with the operator's message. |

```mermaid
stateDiagram-v2
    [*] --> Progressing: no status yet
    Progressing --> Progressing: observedGeneration behind
    Progressing --> Healthy: Ready=True
    Progressing --> Degraded: Ready=False, ProvisioningFailed
    Healthy --> Progressing: spec changed, generation bumped
    Degraded --> Progressing: spec fixed, generation bumped
```

Test health checks offline with the real CLI and a fixture file; no cluster or server is needed. This is what `examples/05-health/health.sh` runs for six fixtures:

```bash
argocd admin settings resource-overrides health \
  examples/05-health/fixtures/database-failed.yaml \
  --argocd-cm-path argocd/config/argocd-cm.yaml
```

```text
STATUS: Degraded
MESSAGE: volume quota exceeded
```

The same ConfigMap carries a check for the `argoproj.io/Application` kind. Argo CD has no built-in health for Applications, so in an app of apps the parent is `Healthy` as soon as the child CRs exist. With this check the parent reports each child's own health, and waves between child Applications wait for the earlier child to be healthy:

```lua
local hs = { status = "Progressing", message = "" }
if obj.status ~= nil and obj.status.health ~= nil and obj.status.health.status ~= nil then
  hs.status = obj.status.health.status
  if obj.status.health.message ~= nil then
    hs.message = obj.status.health.message
  end
end
return hs
```

Lua checks run in a sandbox without the `os` and `io` libraries; keep them pure functions of `obj`. To exclude one object from the app's health entirely (a CronJob whose failures should not mark the app `Degraded`), annotate it with `argocd.argoproj.io/ignore-healthcheck: "true"`.

### 3.7 Resource Tracking and Shared Resources

Argo CD must know which live objects belong to which app, both to diff them and to know what to prune. Since 3.0 it writes an annotation on every object it applies:

```yaml
metadata:
  annotations:
    argocd.argoproj.io/tracking-id: guestbook-dev:apps/Deployment:guestbook-dev/guestbook
```

The value is `<app>:<group>/<kind>:<namespace>/<name>`. Because it names the exact object, a copy of the object (made by a tool that copies annotations) is not mistaken for an app resource and pruned.

| Method (`application.resourceTrackingMethod`) | Marker | Pros | Cons |
| --- | --- | --- | --- |
| `annotation` (default since 3.0) | `argocd.argoproj.io/tracking-id` annotation | No length limit; copies are not adopted | Tools that select by `app.kubernetes.io/instance` no longer find Argo CD objects |
| `annotation+label` | Annotation plus the `app.kubernetes.io/instance` label | Keeps label selectors working | The label is limited to 63 characters and is often set by Helm charts too |
| `label` (pre-3.0 default) | `app.kubernetes.io/instance` label only | Familiar | Helm charts set the same label; copies of objects get adopted and pruned |

When two apps render the same object (a shared namespace or ConfigMap), both write their tracking ID and both see a diff forever. Argo CD raises a `SharedResourceWarning` condition on the second app. Fix the ownership, give the object to one app, and set `FailOnSharedResource=true` so the next overlap fails loudly instead of fighting quietly.

### 3.8 Self-Heal, Drift and What Argo CD Will Not Fix

With `selfHeal: true`, any change to a tracked field of a tracked object triggers a sync back to Git, after a short backoff that grows if the drift keeps coming back (so a controller fighting Argo CD does not cause a tight loop). Self-heal has limits worth knowing before an incident:

| Drift | Detected? | Corrected? |
| --- | --- | --- |
| A field you manage was edited (`kubectl scale`, `kubectl edit`) | yes | yes, with `selfHeal` |
| A tracked object was deleted | yes (`OutOfSync`, health may change) | yes, with `selfHeal` |
| An object was added by hand to the namespace | no; it carries no tracking ID | no. It is not part of the app; enable orphaned-resource warnings in the project to see it |
| A field listed in `ignoreDifferences` changed | no | no, by design |
| A field Argo CD never set (a label added by hand) | no with three-way diff | no |
| A resource kind in `resource.exclusions` | no | no |

The `smoke.sh` test proves the first row against a real cluster: it scales `guestbook` to 3 replicas by hand and waits for Argo CD to restore the 1 replica in Git.

When you must make a temporary live change during an incident, turn self-heal off explicitly rather than racing it:

```bash
argocd app set guestbook-dev --self-heal=false     # or: automated.enabled: false in Git (3.1+)
kubectl -n guestbook-dev scale deployment/guestbook --replicas=5
# ... after the incident: commit the change to Git, then
argocd app set guestbook-dev --self-heal
```

If the app is itself managed by a parent app with `selfHeal`, the parent reverts your `argocd app set`. Change the child's manifest in Git, or pause the parent first.

### 3.9 Pitfalls

| Pitfall | Symptom | Fix |
| --- | --- | --- |
| Lowering `timeout.reconciliation` to speed up deploys | Git host rate limits (`429 Too Many Requests`), repo-server CPU spikes | Use webhooks; keep the timeout at 3 minutes or more. |
| `manifest-generate-paths` missing a base directory | Base changes never reach the overlay app until a hard refresh | List every path the render reads (`.;../../base`). |
| HPA and Argo CD both own `spec.replicas` | App flips between `Synced` and `OutOfSync`; replicas jump back on each sync | Remove `replicas` from Git or add `ignoreDifferences` plus `RespectIgnoreDifferences=true`. |
| Mutating webhook injects fields | Permanent `OutOfSync` on pods' parents, diff shows injected containers or labels | Server-side diff with `IncludeMutationWebhook=true`, or `ignoreDifferences`. |
| Hook Job with a fixed name and no `BeforeHookCreation` | `Job.batch "guestbook-migrate" is invalid: spec.template: field is immutable` | Add `BeforeHookCreation` (it is also the default when no policy is set). |
| Non-idempotent hook | Duplicate data or side effects on every sync, including no-op syncs | Make the hook safe to repeat, or move the work into the app (an operator, a migration tool with state). |
| CR without a health check in an early wave | Next wave starts while the database is still provisioning; app pods crash-loop | Add a Lua health check (3.6) and test it with `argocd admin settings resource-overrides health`. |
| Resource that never becomes healthy | Sync stuck in `Running` with `waiting for healthy state of ...` | Fix the resource, or `argocd app terminate-op`; add `activeDeadlineSeconds` to hook Jobs. |
| Two apps rendering one object | `SharedResourceWarning` and an endless diff | One owner per object; `FailOnSharedResource=true`. |
| Expecting `selfHeal` to remove hand-made objects | An extra Deployment added by hand keeps running | It is not tracked. Use project orphaned-resource warnings and RBAC to stop hand edits. |

### 3.10 Best Practices

- **Use webhooks, not short polling intervals**: they cut deploy latency to seconds without multiplying Git traffic.
- **Annotate monorepo apps with `manifest-generate-paths`**: one push then refreshes only the apps it touches.
- **Prefer server-side diff and server-side apply for clusters with webhooks and operators**: diffs then match what the API server would actually store.
- **Ignore differences narrowly**: one field on one kind, with `RespectIgnoreDifferences=true`; never `kind: "*"` with broad paths.
- **Use waves for health dependencies, not only order**: kind order applies a Service first but does not wait for it.
- **Bound every hook**: `activeDeadlineSeconds` and `backoffLimit` keep a stuck hook from holding a sync open.
- **Write a health check for every CRD you sync in an early wave**, and test it with fixtures in CI.
- **Keep the annotation tracking default**: switch to `annotation+label` only when a tool needs the label.
- **Disable self-heal explicitly during incidents**: a written-down `argocd app set --self-heal=false` beats racing the controller.

### 3.11 Hands-on Exercise

Make the guestbook wait for a database, and prove the order and the health logic before you push.

1. Add `gitops/apps/guestbook/base/database.yaml`: a `Database` object (`apiVersion: example.com/v1`, the shape used in `examples/05-health/fixtures/database-ready.yaml`) with `argocd.argoproj.io/sync-wave: "0"`. Add it to the base `resources`.
2. Run `bash examples/04-sync-order/order.sh` in the toolbox image. The dev assertion fails, and the output shows where the Database sorts: unknown kinds go last in their wave, so it lands after the Service and before the wave-1 Deployment.
3. Update the expected order in `order.sh` (and the object counts in `01-render/render.sh`), then add a fixture with `observedGeneration: 1` and `generation: 2` and assert in `health.sh` that it reports `Progressing`.

Expected output: `01-render`, `03-project-policy`, `04-sync-order` and `05-health` pass, and `04-sync-order` prints `Sync 0 Database/guestbook-db` immediately before `Sync 1 Deployment/guestbook`. `02-validate` fails with `could not find schema for Database`, because no published schema exists for an in-house CRD. Fix it properly by generating a JSON schema from the CRD and adding its location to the `kubeconform` call, or knowingly with `-skip Database`. The health logic you are testing is `resource.customizations.health.example.com_Database` in `argocd/config/argocd-cm.yaml`.

[Back to top ⤴️](#-table-of-contents)

---

## 4. Stage 4: Scaling Delivery: App of Apps, ApplicationSets & Multi-Cluster

Stages 1-3 deployed one app to one cluster. This stage scales that to hundreds of apps across many clusters: bootstrapping with the app-of-apps pattern already used in `argocd/bootstrap/root.yaml`, generating Applications with ApplicationSets (the list, git, cluster, matrix and pull request generators, Go templates and progressive syncs, starting from `argocd/applicationsets/guestbook-envs.yaml`), registering remote clusters as Secrets, and promoting a release from dev to prod.

[Back to top ⤴️](#-table-of-contents)

---

## 5. Stage 5: Security: SSO, RBAC, Multi-Tenancy & Secrets

This stage hardens the install for many teams: SSO through OIDC or Dex, global RBAC in `argocd-rbac-cm` and project roles with scoped tokens, the 3.0 fine-grained RBAC and logs permissions, Applications in any namespace, sync impersonation through `destinationServiceAccounts`, Source Integrity for signed commits, network policies around the components, and keeping secrets out of Git with External Secrets or Sealed Secrets.

[Back to top ⤴️](#-table-of-contents)

---

## 6. Stage 6: Operations: HA, Sharding, Observability & Disaster Recovery

This stage runs Argo CD as production infrastructure: the HA manifests and Redis HA, controller sharding algorithms and when to add shards, repo-server scaling and parallelism limits, the Prometheus metrics that matter (`argocd_app_info`, reconcile and sync durations, repo-server request queues) with alerts, the notifications controller, upgrades without downtime, and backup and restore with `argocd admin export` and `argocd admin import`.

[Back to top ⤴️](#-table-of-contents)

---

## M1. Masterclass: Progressive Delivery with Argo Rollouts

Canary and blue-green releases driven from Git: the Rollout CRD in place of a Deployment, traffic shifting through a service mesh or the Gateway API, automated analysis against Prometheus, and how Argo CD's health checks and resource actions (promote, abort, pause) interact with a Rollout in progress.

[Back to top ⤴️](#-table-of-contents)

---

## M2. Masterclass: Rendered Manifests & the Source Hydrator

Why committing rendered YAML beats rendering at sync time for review and audit, and how the Source Hydrator implements it: `spec.sourceHydrator` with dry and hydrated branches, the commit server, git-note tracking since 3.3, non-root hydration paths since 3.2, and the trade-offs against plain Kustomize or Helm sources.

[Back to top ⤴️](#-table-of-contents)

---

## M3. Masterclass: Config Management Plugins, Resource Actions & Extensions

Extending Argo CD without forking it: a Config Management Plugin sidecar for a tool Argo CD does not bundle, custom resource actions in Lua with parameters, UI extensions built for the React 19 UI in 3.5, and CLI plugins.

[Back to top ⤴️](#-table-of-contents)

---

## M4. Masterclass: Promotion Pipelines Across Environments

Moving a change from dev to staging to prod without copying YAML by hand: image tag updates by CI, Argo CD Image Updater, GitOps Promoter, environment branches versus directories, and gating promotion on sync and health status.

[Back to top ⤴️](#-table-of-contents)

---

## M5. Masterclass: Flagship Blueprint: A Multi-Cluster GitOps Platform

An end-to-end platform built from everything above: a management cluster running HA Argo CD, workload clusters registered by an ApplicationSet cluster generator, per-team projects with SSO groups, add-ons delivered as multi-source Helm apps, progressive delivery for services, alerts and notifications, and a tested restore procedure.

[Back to top ⤴️](#-table-of-contents)

---

## 7. Stage 7: Staff Argo CD Platform Engineer Interview Handbook & Cheatsheet

Interview questions with full answers on GitOps principles, Argo CD internals, scaling and failure modes, platform design, and scenario-based debugging, followed by a one-page staff cheatsheet.

[Back to top ⤴️](#-table-of-contents)

---

## 🧪 Example Projects

| Project | Builds on | What you practise | Stretch goal |
| --- | --- | --- | --- |
| [Starter project](./gitops/apps/guestbook) with [its Argo CD objects](./argocd) (in this repo) | Stages 1-3 | Kustomize overlays, AppProjects, Applications, waves, hooks, Lua health checks, offline validation | Add a staging overlay and app (2.12) and a CRD with a tested health check (3.11). |
| Self-managed Argo CD | [1.4](#14-installing-argo-cd-35-and-the-cli), [2.5](#25-sync-options) | Argo CD upgrading itself from Git with `ServerSideApply=true` | Upgrade 3.4 to 3.5 by changing one line in Git. |
| Third-party add-ons with multi-source Helm | [2.2](#22-source-types-directory-kustomize-helm-oci-and-plugins), [2.3](#23-multiple-sources) | Charts from Helm and OCI registries with values from Git | Same add-on, different values per cluster. |
| Monorepo with 30 apps | [3.2](#32-manifest-generation-and-the-repo-server-cache) | Webhooks, `manifest-generate-paths`, repo-server cache hit rates | Measure refresh time before and after the annotation. |
| Noise-free diffs with operators | [3.3](#33-diffing-how-argo-cd-decides-something-is-outofsync) | Server-side diff, `ignoreDifferences`, `RespectIgnoreDifferences` | An HPA-managed Deployment that stays `Synced`. |
| Fleet of environments from one ApplicationSet | [Stage 4](#4-stage-4-scaling-delivery-app-of-apps-applicationsets--multi-cluster) | Git and cluster generators, Go templates | Progressive sync across three kind clusters. |
| Multi-team platform with SSO | [Stage 5](#5-stage-5-security-sso-rbac-multi-tenancy--secrets) | Dex or OIDC, project roles, apps in any namespace | Impersonation so each team syncs with its own service account. |
| Canary releases | [M1](#m1-masterclass-progressive-delivery-with-argo-rollouts) | Argo Rollouts with Prometheus analysis | Automatic abort on a rising error rate. |

## 📝 Cheat Sheets

### CLI / Commands

```bash
# Install, log in, housekeeping
kubectl apply -n argocd --server-side --force-conflicts -f https://raw.githubusercontent.com/argoproj/argo-cd/v3.5.7/manifests/install.yaml
argocd admin initial-password -n argocd
argocd login <host> --sso                      # or --username admin; add --grpc-web behind HTTP/1 proxies
argocd version                                 # client and server versions
argocd context                                 # list and switch saved servers

# Applications
argocd app list -p <project> -o wide
argocd app get <app> --refresh                 # --hard-refresh also drops cached manifests
argocd app diff <app>                          # exit code 1 when there is a difference
argocd app diff <app> --local <dir> --server-side-generate
argocd app manifests <app> --source live
argocd app sync <app> --prune --timeout 600
argocd app sync <app> --dry-run
argocd app sync <app> --resource apps:Deployment:<name>
argocd app wait <app> --sync --health --timeout 300
argocd app history <app>
argocd app rollback <app> <history-id>         # auto-sync must be off
argocd app terminate-op <app>
argocd app set <app> --sync-policy none        # turn auto-sync off
argocd app set <app> --self-heal=false
argocd app delete <app> --cascade              # --cascade=false orphans the resources

# Projects, repositories, clusters
argocd proj list
argocd proj windows list <project>
argocd proj role create-token <project> <role> --expires-in 24h
argocd repo add <url> --username <u> --password <token>
argocd repo list                               # shows connection status
argocd cluster add <kube-context> --name <name>
argocd cluster list

# Offline tools (no server needed)
argocd admin settings resource-overrides health obj.yaml --argocd-cm-path argocd-cm.yaml
argocd admin settings rbac can <role> get applications '<project>/*' --policy-file policy.csv
argocd admin export -n argocd > backup.yaml
```

### Annotations and Fields Quick Reference

| Task | Code |
| --- | --- |
| Order resources | `argocd.argoproj.io/sync-wave: "-1"` |
| Run before the sync | `argocd.argoproj.io/hook: PreSync` |
| Clean up hooks | `argocd.argoproj.io/hook-delete-policy: BeforeHookCreation,HookSucceeded` |
| Never prune or delete a resource | `argocd.argoproj.io/sync-options: Prune=false,Delete=false` |
| Server-side apply for one resource | `argocd.argoproj.io/sync-options: ServerSideApply=true` |
| Ignore an object that is not in Git | `argocd.argoproj.io/compare-options: IgnoreExtraneous` |
| Server-side diff for one app | `argocd.argoproj.io/compare-options: ServerSideDiff=true` |
| Limit refreshes in a monorepo | `argocd.argoproj.io/manifest-generate-paths: .;../shared` |
| Exclude a resource from app health | `argocd.argoproj.io/ignore-healthcheck: "true"` |
| Force a hard refresh declaratively | `argocd.argoproj.io/refresh: hard` (removed after use) |
| Cascade delete an app | `metadata.finalizers: [resources-finalizer.argocd.argoproj.io]` |
| Create the namespace with labels | `syncOptions: [CreateNamespace=true]` plus `managedNamespaceMetadata.labels` |
| Auto-sync with pruning and drift repair | `syncPolicy.automated: {prune: true, selfHeal: true}` |
| Pause auto-sync without deleting settings | `syncPolicy.automated.enabled: false` |
| Retry failed syncs | `syncPolicy.retry: {limit: 5, backoff: {duration: 10s, factor: 2, maxDuration: 3m}}` |
| Ignore a field owned by another controller | `ignoreDifferences: [{group: apps, kind: Deployment, jsonPointers: [/spec/replicas]}]` |
| Custom health for a CRD | `argocd-cm` key `resource.customizations.health.<group>_<kind>` |

## 📚 Resources

- [Argo CD documentation](https://argo-cd.readthedocs.io/en/stable/)
- [Argo CD upgrade notes](https://argo-cd.readthedocs.io/en/stable/operator-manual/upgrading/overview/)
- [Argo CD releases and changelogs](https://github.com/argoproj/argo-cd/releases)
- [Argo CD source repository](https://github.com/argoproj/argo-cd)
- [Argo project blog](https://blog.argoproj.io/)
- [Argo CD community Helm chart](https://github.com/argoproj/argo-helm)
- [Argo Rollouts documentation](https://argo-rollouts.readthedocs.io/en/stable/)
- [OpenGitOps principles](https://opengitops.dev/)

## 🤝 Contributing

Contributions are welcome. Read the [contributing guide](https://github.com/TheLearningHubOrg/.github/blob/main/CONTRIBUTING.md) and the [code of conduct](https://github.com/TheLearningHubOrg/.github/blob/main/CODE_OF_CONDUCT.md) before you open a pull request. Commit messages follow [Conventional Commits](https://www.conventionalcommits.org/), which drive the automated changelog.

## 📄 License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- [Argo CD](https://argo-cd.readthedocs.io/) and the Argo project maintainers
- [Kustomize](https://kubectl.docs.kubernetes.io/references/kustomize/), used through `kubectl kustomize`
- [kubeconform](https://github.com/yannh/kubeconform) and the [CRDs-catalog](https://github.com/datreeio/CRDs-catalog) schemas
- [kind](https://kind.sigs.k8s.io/), [yq](https://github.com/mikefarah/yq), [jq](https://jqlang.org/) and [ShellCheck](https://www.shellcheck.net/)
- [nginx-unprivileged](https://github.com/nginx/docker-nginx-unprivileged), the image the guestbook runs

## 🌐 Connect with me

- [Twitter](https://twitter.com/manthan_ank)
- [LinkedIn](https://www.linkedin.com/in/manthanank)
- [Facebook](https://www.facebook.com/manthanank/)
- [Instagram](https://www.instagram.com/manthan_ank/)
- [YouTube](https://www.youtube.com/@manthanank)
- [GitHub](https://github.com/manthanank)

## ☕ Support

If you like this learning repository and find it useful, consider buying me a coffee or sponsoring me through GitHub Sponsors. Your support helps me keep these guides up to date. Thank you!

[![Buy Me A Coffee](https://img.shields.io/badge/Buy%20Me%20a%20Coffee-donate-FFDD00?logo=buymeacoffee&logoColor=000)](https://www.buymeacoffee.com/manthanank)

[![Sponsor Me](https://img.shields.io/badge/Sponsor-GitHub-green?logo=github)](https://github.com/sponsors/manthanank)

---

Show your support by 🌟 the repository.
