#!/usr/bin/env bash
# README 3.6: run the custom Lua health checks from argocd/config/argocd-cm.yaml
# against sample objects with the real argocd CLI. No cluster or server needed.
set -euo pipefail
here="$(dirname "$0")"
source "$here/../lib/assert.sh"
source "$here/../lib/argo.sh"
require_tools argocd

cm="$ARGOCD_DIR/config/argocd-cm.yaml"
fixtures="$here/fixtures"

# health <fixture>: the CLI's verdict on one object, flattened to one line.
health() {
  argocd admin settings resource-overrides health "$fixtures/$1" --argocd-cm-path "$cm" 2>&1 \
    | tr '\n' ' ' | sed 's/ *$//'
}

assert_match 'STATUS: Progressing.*Waiting for the operator' "$(health database-new.yaml)" \
  "a Database with no status is Progressing"
assert_match 'STATUS: Healthy.*accepting connections' "$(health database-ready.yaml)" \
  "Ready=True is Healthy"
assert_match 'STATUS: Progressing.*not observed generation 3' "$(health database-stale.yaml)" \
  "a stale observedGeneration wins over an old Ready=True"
assert_match 'STATUS: Degraded.*volume quota exceeded' "$(health database-failed.yaml)" \
  "ProvisioningFailed is Degraded"
assert_match 'STATUS: Degraded.*progress deadline' "$(health child-app-degraded.yaml)" \
  "a parent app sees a child Application's Degraded health"
assert_match 'STATUS: Progressing' "$(health child-app-new.yaml)" \
  "a child Application with no status yet is Progressing"

finish
