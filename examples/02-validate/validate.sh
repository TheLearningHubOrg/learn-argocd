#!/usr/bin/env bash
# README 2.8: validate rendered workloads against the Kubernetes schemas and the
# Argo CD manifests against the Application/AppProject/ApplicationSet CRD
# schemas, offline from a cluster. Catches typos Argo CD would only report as
# a ComparisonError after you push.
set -euo pipefail
here="$(dirname "$0")"
source "$here/../lib/assert.sh"
source "$here/../lib/argo.sh"
require_tools kubectl kubeconform yq

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

crd_schemas='https://raw.githubusercontent.com/datreeio/CRDs-catalog/main/{{.Group}}/{{.ResourceKind}}_{{.ResourceAPIVersion}}.json'

validate() {
  kubeconform -strict -summary -kubernetes-version 1.36.0 \
    -schema-location default \
    -schema-location "$crd_schemas" \
    -cache "$work" "$@"
}

for overlay in dev prod; do
  render "overlays/$overlay" > "$work/$overlay.yaml"
  if out="$(validate "$work/$overlay.yaml" 2>&1)"; then
    assert_match 'Invalid: 0, Errors: 0' "$out" "overlays/$overlay passes strict validation"
  else
    assert_eq "valid" "$out" "overlays/$overlay passes strict validation"
  fi
done

if out="$(validate "$ARGOCD_DIR/bootstrap" "$ARGOCD_DIR/apps" "$ARGOCD_DIR/applicationsets" "$ARGOCD_DIR/config" 2>&1)"; then
  assert_match 'Valid: 7, Invalid: 0, Errors: 0' "$out" "all seven Argo CD manifests match their CRD schemas"
else
  assert_eq "valid" "$out" "all seven Argo CD manifests match their CRD schemas"
fi

# Negative cases. "selfheal" (lower-case h) is the classic typo: the app looks
# right in review but never self-heals. The CRD schema has no such field, so
# strict validation catches it before the push instead of after.
yq '.spec.syncPolicy.automated.selfheal = true | del(.spec.syncPolicy.automated.selfHeal)' \
  "$ARGOCD_DIR/apps/guestbook-dev.yaml" > "$work/typo.yaml"
yq '.spec.syncPolicy.retry.limit = "five"' "$ARGOCD_DIR/apps/guestbook-dev.yaml" > "$work/wrong-type.yaml"

for case in typo:selfheal wrong-type:limit; do
  file="${case%%:*}" field="${case#*:}"
  if out="$(validate "$work/$file.yaml" 2>&1)"; then
    assert_eq "rejected" "accepted" "$file.yaml is rejected"
  else
    assert_match "$field" "$out" "$file.yaml is rejected and the error names $field"
  fi
done

finish
