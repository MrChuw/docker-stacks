# Radicle Heartwood node (rad + radicle-node).
# Published by .github/workflows/docker.yml when a `radicle/v<version>` tag is pushed.
# The workflow does not pass build args, so RADICLE_VERSION and its checksums below
# must match the tag you push (and `radicle_version` in main.yml).
FROM alpine:3.23

LABEL org.opencontainers.image.title="Radicle node" \
      org.opencontainers.image.description="Radicle Heartwood node/seed" \
      org.opencontainers.image.source="https://github.com/mrchuw/docker-stacks"

ARG RADICLE_VERSION=1.10.3

RUN apk add --no-cache \
      ca-certificates \
      git \
      jq \
      openssh-client \
      tzdata

# Buildx supplies TARGETARCH automatically. Verify the release tarball before use.
ARG TARGETARCH
RUN set -eu; \
    case "${TARGETARCH}" in \
      amd64) ARCH="x86_64-unknown-linux-musl"; \
             SHA256="3d78e3ffc17f9e6eca7fcd3acc439f2252060532eb457cf17f2747fed4cc6751" ;; \
      arm64) ARCH="aarch64-unknown-linux-musl"; \
             SHA256="822c1ea1da7dd3a2a7f98da6d93b95359b5b9b0e302b8535bea377a2441e596f" ;; \
      *) echo "Unsupported architecture: ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    apk add --no-cache --virtual .fetch-deps curl xz; \
    curl -fsSL "https://files.radicle.xyz/releases/${RADICLE_VERSION}/radicle-${RADICLE_VERSION}-${ARCH}.tar.xz" \
      -o /tmp/radicle.tar.xz; \
    echo "${SHA256}  /tmp/radicle.tar.xz" | sha256sum -c -; \
    tar -xJf /tmp/radicle.tar.xz -C /tmp; \
    install -m 0755 /tmp/radicle-"${RADICLE_VERSION}"-"${ARCH}"/bin/* /usr/local/bin/; \
    rm -rf /tmp/radicle.tar.xz /tmp/radicle-"${RADICLE_VERSION}"-"${ARCH}"; \
    apk del .fetch-deps

# Keys and the node database live in /radicle; never run the daemon as root.
RUN addgroup -g 1000 radicle && \
    adduser -D -u 1000 -G radicle -h /radicle radicle && \
    mkdir -p /radicle && chown radicle:radicle /radicle

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod 0755 /usr/local/bin/entrypoint.sh

ENV HOME=/radicle \
    RAD_HOME=/radicle \
    RAD_LISTEN_ADDRESS=0.0.0.0:8776 \
    RAD_LOG_LEVEL=info

USER radicle
WORKDIR /radicle

EXPOSE 8776
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
    CMD rad node status --only nid >/dev/null 2>&1 || exit 1

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
