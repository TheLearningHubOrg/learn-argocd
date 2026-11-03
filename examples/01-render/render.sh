#!/usr/bin/env bash
# README 1.5 and 2.2: render the overlays the way Argo CD's repo-server does and
# check what each environment really receives.
set -euo pipefail
here="$(dirname "$0")"
source "$here/../lib/assert.sh"
source "$here/../lib/argo.sh"
require_tools kubectl yq jq

dev="$(render_json overlays/dev)"
prod="$(render_json overlays/prod)"

q() { jq -r "$2" <<<"$1"; }

assert_eq "ConfigMap Deployment Job Job Service ServiceAccount" \
  "$(q "$dev" '[.[].kind] | sort | join(" ")')" "dev renders six objects (two of them hooks)"
assert_eq "ConfigMap Deployment Job Job PodDisruptionBudget Service ServiceAccount" \
  "$(q "$prod" '[.[].kind] | sort | join(" ")')" "prod adds a PodDisruptionBudget"

assert_eq "guestbook-dev" "$(q "$dev" '[.[].metadata.namespace] | unique | join(",")')" \
  "every dev object lands in guestbook-dev"
assert_eq "guestbook-prod" "$(q "$prod" '[.[].metadata.namespace] | unique | join(",")')" \
  "every prod object lands in guestbook-prod"

assert_eq "1" "$(q "$dev" '.[] | select(.kind=="Deployment") | .spec.replicas')" "dev runs one replica"
assert_eq "3" "$(q "$prod" '.[] | select(.kind=="Deployment") | .spec.replicas')" "prod runs three replicas"

dev_cm="$(q "$dev" '.[] | select(.kind=="ConfigMap") | .metadata.name')"
prod_cm="$(q "$prod" '.[] | select(.kind=="ConfigMap") | .metadata.name')"
assert_match '^guestbook-site-[a-z0-9]{10}$' "$dev_cm" "the generated ConfigMap name carries a content hash"
assert_eq "$dev_cm" "$(q "$dev" '.[] | select(.kind=="Deployment") | .spec.template.spec.volumes[] | select(.name=="site") | .configMap.name')" \
  "the Deployment mounts the hashed name, so a content change rolls the pods"
if [[ "$dev_cm" != "$prod_cm" ]]; then same=no; else same=yes; fi
assert_eq "no" "$same" "dev and prod pages differ, so their hashes differ"

assert_match 'Environment: dev' "$(q "$dev" '.[] | select(.kind=="ConfigMap") | .data["index.html"]')" \
  "the dev overlay replaced index.html (behavior: merge)"
assert_match 'location = /healthz' "$(q "$dev" '.[] | select(.kind=="ConfigMap") | .data["default.conf"]')" \
  "the merge kept default.conf from the base"

assert_eq "PreSync,PostSync" \
  "$(q "$dev" '[.[] | .metadata.annotations["argocd.argoproj.io/hook"] // empty] | join(",")')" \
  "both hook annotations survive the build"
assert_eq "app.kubernetes.io/name,app.kubernetes.io/part-of" \
  "$(q "$prod" '.[] | select(.kind=="Deployment") | .spec.selector.matchLabels | keys | join(",")')" \
  "the environment label is not part of the immutable selector"

finish
