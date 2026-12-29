#!/usr/bin/env bash
# End-to-end test against a real cluster: install Argo CD, register the
# guestbook project, point a dev Application at this repo and wait for Argo CD
# to sync it. Not run by run-all.sh because it needs a cluster:
#   kind create cluster --name learn-argocd
#   bash examples/cluster/smoke.sh
# REPO_URL and REVISION choose what Argo CD pulls (CI passes the commit SHA).
set -euo pipefail
here="$(dirname "$0")"
source "$here/../lib/assert.sh"
source "$here/../lib/argo.sh"
require_tools kubectl yq jq curl

ARGOCD_VERSION="${ARGOCD_VERSION:-v3.5.7}"
REPO_URL="${REPO_URL:-https://github.com/TheLearningHubOrg/learn-argocd.git}"
REVISION="${REVISION:-main}"
local_port="${LOCAL_PORT:-18080}"
ns=guestbook-dev

echo "  installing Argo CD $ARGOCD_VERSION"
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f - >/dev/null
# Server-side apply: the ApplicationSet CRD is too large for the
# last-applied-configuration annotation that client-side apply writes.
kubectl apply -n argocd --server-side --force-conflicts \
  -f "https://raw.githubusercontent.com/argoproj/argo-cd/${ARGOCD_VERSION}/manifests/install.yaml" >/dev/null
kubectl apply -n argocd --server-side --field-manager=learn-argocd -f "$ARGOCD_DIR/config/argocd-cm.yaml" >/dev/null
kubectl -n argocd rollout status deployment/argocd-repo-server --timeout=300s
kubectl -n argocd rollout status statefulset/argocd-application-controller --timeout=300s

# The project as committed; the Application retargeted at the commit under test.
kubectl apply -f "$ARGOCD_DIR/apps/guestbook-project.yaml"
yq ".spec.source.repoURL = \"$REPO_URL\" | .spec.source.targetRevision = \"$REVISION\"" \
  "$ARGOCD_DIR/apps/guestbook-dev.yaml" | kubectl apply -f -

app_state() {
  kubectl -n argocd get application guestbook-dev -o json \
    | jq -r '"\(.status.sync.status // "-") \(.status.health.status // "-")"'
}

state=""
op_phase=""
for _ in $(seq 1 60); do
  state="$(app_state)"
  op_phase="$(kubectl -n argocd get application guestbook-dev -o jsonpath='{.status.operationState.phase}')"
  [[ "$state" == "Synced Healthy" && "$op_phase" == "Succeeded" ]] && break
  sleep 5
done
assert_eq "Synced Healthy" "$state" "guestbook-dev reaches Synced and Healthy"
assert_eq "restricted" \
  "$(kubectl get namespace "$ns" -o jsonpath='{.metadata.labels.pod-security\.kubernetes\.io/enforce}')" \
  "CreateNamespace applied the managedNamespaceMetadata label"
assert_eq "Succeeded" \
  "$op_phase" \
  "the sync operation, hooks included, succeeded"

kubectl -n "$ns" port-forward service/guestbook "$local_port:80" >/dev/null 2>&1 &
pf_pid=$!
trap 'kill "$pf_pid" 2>/dev/null || true' EXIT
for _ in $(seq 1 30); do
  curl -fsS "http://127.0.0.1:$local_port/healthz" >/dev/null 2>&1 && break
  sleep 1
done
assert_eq "ok" "$(curl -fsS "http://127.0.0.1:$local_port/healthz")" "GET /healthz returns ok"
assert_match 'Environment: dev' "$(curl -fsS "http://127.0.0.1:$local_port/")" "GET / serves the dev page"

# Self-heal: drift the live state by hand and watch Argo CD put it back.
kubectl -n "$ns" scale deployment/guestbook --replicas=3 >/dev/null
replicas=""
for _ in $(seq 1 36); do
  replicas="$(kubectl -n "$ns" get deployment guestbook -o jsonpath='{.spec.replicas}')"
  [[ "$replicas" == "1" ]] && break
  sleep 5
done
assert_eq "1" "$replicas" "selfHeal reverted a manual scale to the replica count in Git"

finish
