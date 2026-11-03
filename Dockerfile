# Toolbox image for the starter project. It renders the guestbook overlays,
# validates every manifest against its schema, checks the Applications against
# their AppProject, predicts sync order and runs the Lua health checks.
#   docker build -t learn-argocd .
#   docker run --rm learn-argocd
# No server runs here: Argo CD itself runs in a cluster (see examples/cluster).

# ---- fetch: download pinned, checksum-verified CLI binaries -----------------
FROM alpine:3.22 AS fetch
ARG TARGETARCH=amd64
ARG KUBECTL_VERSION=v1.36.6
ARG KUBECONFORM_VERSION=v0.8.0
ARG ARGOCD_VERSION=v3.5.7
RUN apk add --no-cache curl
WORKDIR /dl
RUN curl -fsSLO "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/${TARGETARCH}/kubectl" \
 && echo "$(curl -fsSL "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/${TARGETARCH}/kubectl.sha256")  kubectl" | sha256sum -c - \
 && chmod 0755 kubectl
RUN curl -fsSLO "https://github.com/yannh/kubeconform/releases/download/${KUBECONFORM_VERSION}/kubeconform-linux-${TARGETARCH}.tar.gz" \
 && curl -fsSL "https://github.com/yannh/kubeconform/releases/download/${KUBECONFORM_VERSION}/CHECKSUMS" \
    | grep " kubeconform-linux-${TARGETARCH}.tar.gz\$" | sha256sum -c - \
 && tar -xzf "kubeconform-linux-${TARGETARCH}.tar.gz" kubeconform \
 && chmod 0755 kubeconform
RUN curl -fsSLO "https://github.com/argoproj/argo-cd/releases/download/${ARGOCD_VERSION}/argocd-linux-${TARGETARCH}" \
 && curl -fsSL "https://github.com/argoproj/argo-cd/releases/download/${ARGOCD_VERSION}/cli_checksums.txt" \
    | grep " argocd-linux-${TARGETARCH}\$" | sha256sum -c - \
 && mv "argocd-linux-${TARGETARCH}" argocd \
 && chmod 0755 argocd

# ---- lint: fail the build if any example script has ShellCheck warnings ------
FROM koalaman/shellcheck-alpine:stable AS lint
WORKDIR /src
COPY examples ./examples
RUN find examples -name '*.sh' -print0 | xargs -0 -r shellcheck -x --severity=warning

# ---- runtime ----------------------------------------------------------------
FROM alpine:3.22 AS runtime
RUN apk add --no-cache bash coreutils curl grep jq sed yq-go \
 && adduser -D learner
COPY --from=fetch /dl/kubectl /dl/kubeconform /dl/argocd /usr/local/bin/
WORKDIR /home/learner
COPY --chown=learner:learner gitops ./gitops
COPY --chown=learner:learner argocd ./argocd
COPY --from=lint --chown=learner:learner /src/examples ./examples
USER learner
CMD ["bash", "examples/run-all.sh"]
