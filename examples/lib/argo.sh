# shellcheck shell=bash
# Helpers shared by the example scripts. Source after assert.sh.
# Needs: kubectl (for its built-in Kustomize), yq (mikefarah, v4), jq, and for
# some examples kubeconform and the argocd CLI. The Docker image has them all.

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
GITOPS_DIR="$ROOT_DIR/gitops"
ARGOCD_DIR="$ROOT_DIR/argocd"
export ROOT_DIR GITOPS_DIR ARGOCD_DIR

require_tools() {
  local tool
  for tool in "$@"; do
    if ! command -v "$tool" >/dev/null 2>&1; then
      echo "  missing tool: $tool (use the Docker image: docker build -t learn-argocd . && docker run --rm learn-argocd)"
      exit 1
    fi
  done
}

# render <overlay>: the multi-document YAML Argo CD's repo-server would produce
# for gitops/apps/guestbook/<overlay> (it runs the same Kustomize build).
render() {
  kubectl kustomize "$GITOPS_DIR/apps/guestbook/$1"
}

# render_json <overlay>: the same objects as one JSON array.
render_json() {
  render "$1" | yq -o=json -I=0 '.' | jq -s '.'
}

# yaml_json <file>...: every document in the given YAML files as one JSON array.
yaml_json() {
  yq -o=json -I=0 '.' "$@" | jq -s '.'
}
