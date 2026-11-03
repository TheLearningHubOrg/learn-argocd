#!/usr/bin/env bash
# README 3.4 and 3.5: predict the order Argo CD applies resources in, from the
# hook and sync-wave annotations, before anything touches a cluster.
set -euo pipefail
here="$(dirname "$0")"
source "$here/../lib/assert.sh"
source "$here/../lib/argo.sh"
require_tools kubectl yq jq

# order <json-array>: the apply order as one "|"-separated line.
order() { jq -r -f "$here/sync-order.jq" <<<"$1" | paste -sd'|' -; }

assert_eq "PreSync 0 Job/guestbook-migrate|Sync 0 ServiceAccount/guestbook|Sync 0 ConfigMap/guestbook-site-<hash>|Sync 0 Service/guestbook|Sync 1 Deployment/guestbook|PostSync 0 Job/guestbook-smoke-test" \
  "$(order "$(render_json overlays/dev)")" "dev: migrate, config and Service, then the Deployment, then the smoke test"

assert_eq "PreSync 0 Job/guestbook-migrate|Sync 0 PodDisruptionBudget/guestbook|Sync 0 ServiceAccount/guestbook|Sync 0 ConfigMap/guestbook-site-<hash>|Sync 0 Service/guestbook|Sync 1 Deployment/guestbook|PostSync 0 Job/guestbook-smoke-test" \
  "$(order "$(render_json overlays/prod)")" "prod: the PDB exists before any pod it protects"

# The root app's children: the project (wave -1) must exist before the
# Applications that reference it.
assert_eq "Sync -1 AppProject/guestbook|Sync 0 Application/guestbook-dev|Sync 0 Application/guestbook-prod" \
  "$(order "$(yaml_json "$ARGOCD_DIR"/apps/*.yaml)")" "root app: AppProject first, then the Applications"

# Without the wave annotation the Deployment still follows the Service (kind
# order), but it no longer waits for wave 0 to be Healthy first.
no_wave="$(render_json overlays/dev | jq 'map(if .kind == "Deployment" then del(.metadata.annotations["argocd.argoproj.io/sync-wave"]) else . end)')"
assert_match 'Sync 0 Service/guestbook\|Sync 0 Deployment/guestbook' "$(order "$no_wave")" \
  "without a wave the Deployment joins wave 0, still after the Service"

finish
