#!/usr/bin/env bash
# README 2.6: check every Application against its AppProject and the
# repo's house rules, then prove each rule fires on a deliberately bad app.
set -euo pipefail
here="$(dirname "$0")"
source "$here/../lib/assert.sh"
source "$here/../lib/argo.sh"
require_tools yq jq

manifests="$(yaml_json "$ARGOCD_DIR"/bootstrap/*.yaml "$ARGOCD_DIR"/apps/*.yaml)"
projects="$(jq '[.[] | select(.kind == "AppProject")]' <<<"$manifests")"
apps="$(jq '[.[] | select(.kind == "Application")]' <<<"$manifests")"

# check <apps-json-array>: print every violation, sorted.
check() {
  jq -n -r --argjson apps "$1" --argjson projects "$projects" \
    '{apps: $apps, projects: $projects}' | jq -r -f "$here/policy.jq" | sort
}

assert_eq "guestbook-dev guestbook-prod root" "$(jq -r '[.[].metadata.name] | sort | join(" ")' <<<"$apps")" \
  "found the root app and both guestbook apps"
assert_eq "" "$(check "$apps")" "every Application in the repo passes"

dev="$(jq '.[] | select(.metadata.name == "guestbook-dev")' <<<"$apps")"
# bad <jq-filter>: guestbook-dev with one thing broken, as a one-element array.
bad() { jq -c "[$1]" <<<"$dev"; }

assert_match 'uses the default project' "$(check "$(bad '.spec.project = "default"')")" \
  "an app in the default project is rejected"
assert_match 'project payments does not exist' "$(check "$(bad '.spec.project = "payments"')")" \
  "an app in an unknown project is rejected"
assert_match 'not in the sourceRepos' "$(check "$(bad '.spec.source.repoURL = "https://github.com/someone/fork.git"')")" \
  "a repo outside sourceRepos is rejected"
assert_match 'destination kube-system is not allowed' "$(check "$(bad '.spec.destination.namespace = "kube-system"')")" \
  "a namespace outside the project's destinations is rejected"
assert_match 'missing resources-finalizer' "$(check "$(bad 'del(.metadata.finalizers)')")" \
  "an app without the cascade finalizer is flagged"
assert_match 'targetRevision is HEAD' "$(check "$(bad 'del(.spec.source.targetRevision)')")" \
  "an omitted targetRevision (it defaults to HEAD) is flagged"
assert_match 'prod must not sync automatically' "$(check "$(bad '.spec.destination.namespace = "guestbook-prod"')")" \
  "automated sync into prod is flagged"

finish
