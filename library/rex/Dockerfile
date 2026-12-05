# renovate: datasource=github-releases depName=openai/codex versioning=regex:^rust-v(?<major>[0-9]+)[.](?<minor>[0-9]+)[.](?<patch>[0-9]+)$
ARG CODEX_VERSION=rust-v0.174.0
# renovate: datasource=github-releases depName=anthropics/claude-code
ARG CLAUDE_CODE_VERSION=v2.1.337
# renovate: datasource=custom.antigravity depName=antigravity
ARG ANTIGRAVITY_VERSION=1.5.25
# renovate: datasource=github-releases depName=earendil-works/pi
ARG PI_VERSION=v1.8.0
# renovate: datasource=github-releases depName=anomalyco/opencode
ARG OPENCODE_VERSION=v2.4.5
# renovate: datasource=github-releases depName=charmbracelet/crush
ARG CRUSH_VERSION=v0.105.0
ARG ALPINE_IMAGE=docker.io/library/alpine:3.23@sha256:469c9ea410b9215eaee7976ba6c0639039b444be8e5d638f7abbada189971eb2
ARG DEBIAN_IMAGE=docker.io/library/debian:bookworm-slim@sha256:e67eeead736ff7bbe258ef088bff683635c561b1fcfefad0806c1df4ab49ce0e
ARG ROCKY_IMAGE=docker.io/rockylinux/rockylinux:9@sha256:bb5755f96bec05ff26165e779ec843d7167544be9e50770508f307019a6d05c4

FROM ${ALPINE_IMAGE} AS alpine
ARG ALPINE_IMAGE
RUN apk add --no-cache ca-certificates curl tar gzip coreutils bash jq git libstdc++ libgcc ripgrep && adduser -D -u 10001 -h /home/rex rex
COPY package-licenses.sh install-rex.sh install-tools.sh /usr/local/lib/rex/
ARG VERSION
RUN sh /usr/local/lib/rex/install-rex.sh && rex version | grep -Fx "rex $VERSION"
COPY BASE.md TOOLS.md /usr/share/doc/rex-workspace/
LABEL org.opencontainers.image.base.name="${ALPINE_IMAGE}" \
      org.opencontainers.image.licenses="NOASSERTION" \
      io.anza-labs.license.rex="NOASSERTION" \
      io.anza-labs.license.rex.source="https://www.superlogical.com/rex/download" \
      io.anza-labs.license.os-packages="file:///usr/share/doc/rex-workspace/os-packages.tsv"
ENV HOME=/home/rex SHELL=/bin/sh
RUN mkdir -p /workspace && chown rex:rex /workspace
WORKDIR /workspace
VOLUME ["/home/rex", "/workspace"]
ENTRYPOINT ["/usr/local/bin/rex", "server", "run"]

FROM alpine AS alpine-codex
ARG CODEX_VERSION
LABEL org.opencontainers.image.title="Rex workspace (alpine-codex)" \
      io.anza-labs.license.codex="Apache-2.0" \
      io.anza-labs.license.codex.url="https://raw.githubusercontent.com/openai/codex/${CODEX_VERSION}/LICENSE"
RUN bash /usr/local/lib/rex/install-tools.sh codex && sh /usr/local/lib/rex/package-licenses.sh
USER rex

FROM alpine AS alpine-claude-code
ARG CLAUDE_CODE_VERSION
LABEL org.opencontainers.image.title="Rex workspace (alpine-claude-code)" \
      io.anza-labs.license.claude-code="LicenseRef-Anthropic-Commercial" \
      io.anza-labs.license.claude-code.url="https://raw.githubusercontent.com/anthropics/claude-code/${CLAUDE_CODE_VERSION}/LICENSE.md"
RUN bash /usr/local/lib/rex/install-tools.sh claude-code && sh /usr/local/lib/rex/package-licenses.sh
USER rex

FROM alpine AS alpine-antigravity
ARG ANTIGRAVITY_VERSION
LABEL org.opencontainers.image.title="Rex workspace (alpine-antigravity)" \
      io.anza-labs.license.antigravity="LicenseRef-Google-Antigravity" \
      io.anza-labs.license.antigravity.url="https://antigravity.google/terms/"
RUN bash /usr/local/lib/rex/install-tools.sh antigravity && sh /usr/local/lib/rex/package-licenses.sh
USER rex

FROM alpine AS alpine-pi
ARG PI_VERSION
LABEL org.opencontainers.image.title="Rex workspace (alpine-pi)" \
      io.anza-labs.license.npm-packages="file:///usr/share/doc/rex-workspace/npm-packages.tsv" \
      io.anza-labs.license.pi="MIT" \
      io.anza-labs.license.pi.url="https://raw.githubusercontent.com/earendil-works/pi/${PI_VERSION}/LICENSE"
RUN apk add --no-cache nodejs pnpm && bash /usr/local/lib/rex/install-tools.sh pi && sh /usr/local/lib/rex/package-licenses.sh
USER rex

FROM alpine AS alpine-opencode
ARG OPENCODE_VERSION
LABEL org.opencontainers.image.title="Rex workspace (alpine-opencode)" \
      io.anza-labs.license.opencode="MIT" \
      io.anza-labs.license.opencode.url="https://raw.githubusercontent.com/anomalyco/opencode/${OPENCODE_VERSION}/LICENSE"
RUN bash /usr/local/lib/rex/install-tools.sh opencode && sh /usr/local/lib/rex/package-licenses.sh
USER rex

FROM alpine AS alpine-crush
ARG CRUSH_VERSION
LABEL org.opencontainers.image.title="Rex workspace (alpine-crush)" \
      io.anza-labs.license.crush="FSL-1.1-MIT" \
      io.anza-labs.license.crush.url="https://raw.githubusercontent.com/charmbracelet/crush/${CRUSH_VERSION}/LICENSE.md"
RUN bash /usr/local/lib/rex/install-tools.sh crush && sh /usr/local/lib/rex/package-licenses.sh
USER rex

FROM alpine AS alpine-all
ARG CODEX_VERSION
ARG CLAUDE_CODE_VERSION
ARG ANTIGRAVITY_VERSION
ARG OPENCODE_VERSION
LABEL org.opencontainers.image.title="Rex workspace (alpine-all)" \
      io.anza-labs.license.codex="Apache-2.0" \
      io.anza-labs.license.codex.url="https://raw.githubusercontent.com/openai/codex/${CODEX_VERSION}/LICENSE" \
      io.anza-labs.license.claude-code="LicenseRef-Anthropic-Commercial" \
      io.anza-labs.license.claude-code.url="https://raw.githubusercontent.com/anthropics/claude-code/${CLAUDE_CODE_VERSION}/LICENSE.md" \
      io.anza-labs.license.antigravity="LicenseRef-Google-Antigravity" \
      io.anza-labs.license.antigravity.url="https://antigravity.google/terms/" \
      io.anza-labs.license.opencode="MIT" \
      io.anza-labs.license.opencode.url="https://raw.githubusercontent.com/anomalyco/opencode/${OPENCODE_VERSION}/LICENSE"
RUN bash /usr/local/lib/rex/install-tools.sh all && sh /usr/local/lib/rex/package-licenses.sh
USER rex

FROM ${DEBIAN_IMAGE} AS debian
ARG DEBIAN_IMAGE
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl tar gzip bash jq git ripgrep && rm -rf /var/lib/apt/lists/* && useradd -m -u 10001 rex
COPY package-licenses.sh install-rex.sh install-tools.sh /usr/local/lib/rex/
ARG VERSION
RUN sh /usr/local/lib/rex/install-rex.sh && rex version | grep -Fx "rex $VERSION"
COPY BASE.md TOOLS.md /usr/share/doc/rex-workspace/
LABEL org.opencontainers.image.base.name="${DEBIAN_IMAGE}" \
      org.opencontainers.image.licenses="NOASSERTION" \
      io.anza-labs.license.rex="NOASSERTION" \
      io.anza-labs.license.rex.source="https://www.superlogical.com/rex/download" \
      io.anza-labs.license.os-packages="file:///usr/share/doc/rex-workspace/os-packages.tsv"
ENV HOME=/home/rex SHELL=/bin/sh
RUN mkdir -p /workspace && chown rex:rex /workspace
WORKDIR /workspace
VOLUME ["/home/rex", "/workspace"]
ENTRYPOINT ["/usr/local/bin/rex", "server", "run"]

FROM debian AS debian-codex
ARG CODEX_VERSION
LABEL org.opencontainers.image.title="Rex workspace (debian-codex)" \
      io.anza-labs.license.codex="Apache-2.0" \
      io.anza-labs.license.codex.url="https://raw.githubusercontent.com/openai/codex/${CODEX_VERSION}/LICENSE"
RUN bash /usr/local/lib/rex/install-tools.sh codex && sh /usr/local/lib/rex/package-licenses.sh
USER rex

FROM debian AS debian-claude-code
ARG CLAUDE_CODE_VERSION
LABEL org.opencontainers.image.title="Rex workspace (debian-claude-code)" \
      io.anza-labs.license.claude-code="LicenseRef-Anthropic-Commercial" \
      io.anza-labs.license.claude-code.url="https://raw.githubusercontent.com/anthropics/claude-code/${CLAUDE_CODE_VERSION}/LICENSE.md"
RUN bash /usr/local/lib/rex/install-tools.sh claude-code && sh /usr/local/lib/rex/package-licenses.sh
USER rex

FROM debian AS debian-antigravity
ARG ANTIGRAVITY_VERSION
LABEL org.opencontainers.image.title="Rex workspace (debian-antigravity)" \
      io.anza-labs.license.antigravity="LicenseRef-Google-Antigravity" \
      io.anza-labs.license.antigravity.url="https://antigravity.google/terms/"
RUN bash /usr/local/lib/rex/install-tools.sh antigravity && sh /usr/local/lib/rex/package-licenses.sh
USER rex

FROM debian AS debian-pi
ARG PI_VERSION
LABEL org.opencontainers.image.title="Rex workspace (debian-pi)" \
      io.anza-labs.license.pi="MIT" \
      io.anza-labs.license.pi.url="https://raw.githubusercontent.com/earendil-works/pi/${PI_VERSION}/LICENSE"
RUN bash /usr/local/lib/rex/install-tools.sh pi && sh /usr/local/lib/rex/package-licenses.sh
USER rex

FROM debian AS debian-opencode
ARG OPENCODE_VERSION
LABEL org.opencontainers.image.title="Rex workspace (debian-opencode)" \
      io.anza-labs.license.opencode="MIT" \
      io.anza-labs.license.opencode.url="https://raw.githubusercontent.com/anomalyco/opencode/${OPENCODE_VERSION}/LICENSE"
RUN bash /usr/local/lib/rex/install-tools.sh opencode && sh /usr/local/lib/rex/package-licenses.sh
USER rex

FROM debian AS debian-crush
ARG CRUSH_VERSION
LABEL org.opencontainers.image.title="Rex workspace (debian-crush)" \
      io.anza-labs.license.crush="FSL-1.1-MIT" \
      io.anza-labs.license.crush.url="https://raw.githubusercontent.com/charmbracelet/crush/${CRUSH_VERSION}/LICENSE.md"
RUN bash /usr/local/lib/rex/install-tools.sh crush && sh /usr/local/lib/rex/package-licenses.sh
USER rex

FROM debian AS debian-all
ARG CODEX_VERSION
ARG CLAUDE_CODE_VERSION
ARG ANTIGRAVITY_VERSION
ARG OPENCODE_VERSION
LABEL org.opencontainers.image.title="Rex workspace (debian-all)" \
      io.anza-labs.license.codex="Apache-2.0" \
      io.anza-labs.license.codex.url="https://raw.githubusercontent.com/openai/codex/${CODEX_VERSION}/LICENSE" \
      io.anza-labs.license.claude-code="LicenseRef-Anthropic-Commercial" \
      io.anza-labs.license.claude-code.url="https://raw.githubusercontent.com/anthropics/claude-code/${CLAUDE_CODE_VERSION}/LICENSE.md" \
      io.anza-labs.license.antigravity="LicenseRef-Google-Antigravity" \
      io.anza-labs.license.antigravity.url="https://antigravity.google/terms/" \
      io.anza-labs.license.opencode="MIT" \
      io.anza-labs.license.opencode.url="https://raw.githubusercontent.com/anomalyco/opencode/${OPENCODE_VERSION}/LICENSE"
RUN bash /usr/local/lib/rex/install-tools.sh all && sh /usr/local/lib/rex/package-licenses.sh
USER rex

FROM ${ROCKY_IMAGE} AS rocky
ARG ROCKY_IMAGE
RUN dnf install -y ca-certificates curl-minimal tar gzip shadow-utils bash jq git && dnf clean all && useradd -m -u 10001 rex
COPY package-licenses.sh install-rex.sh install-tools.sh /usr/local/lib/rex/
ARG VERSION
RUN sh /usr/local/lib/rex/install-rex.sh && rex version | grep -Fx "rex $VERSION"
COPY BASE.md TOOLS.md /usr/share/doc/rex-workspace/
LABEL org.opencontainers.image.base.name="${ROCKY_IMAGE}" \
      org.opencontainers.image.licenses="NOASSERTION" \
      io.anza-labs.license.rex="NOASSERTION" \
      io.anza-labs.license.rex.source="https://www.superlogical.com/rex/download" \
      io.anza-labs.license.os-packages="file:///usr/share/doc/rex-workspace/os-packages.tsv"
ENV HOME=/home/rex SHELL=/bin/sh
RUN mkdir -p /workspace && chown rex:rex /workspace
WORKDIR /workspace
VOLUME ["/home/rex", "/workspace"]
ENTRYPOINT ["/usr/local/bin/rex", "server", "run"]

FROM rocky AS rocky-codex
ARG CODEX_VERSION
LABEL org.opencontainers.image.title="Rex workspace (rocky-codex)" \
      io.anza-labs.license.codex="Apache-2.0" \
      io.anza-labs.license.codex.url="https://raw.githubusercontent.com/openai/codex/${CODEX_VERSION}/LICENSE"
RUN bash /usr/local/lib/rex/install-tools.sh codex && sh /usr/local/lib/rex/package-licenses.sh
USER rex

FROM rocky AS rocky-claude-code
ARG CLAUDE_CODE_VERSION
LABEL org.opencontainers.image.title="Rex workspace (rocky-claude-code)" \
      io.anza-labs.license.claude-code="LicenseRef-Anthropic-Commercial" \
      io.anza-labs.license.claude-code.url="https://raw.githubusercontent.com/anthropics/claude-code/${CLAUDE_CODE_VERSION}/LICENSE.md"
RUN bash /usr/local/lib/rex/install-tools.sh claude-code && sh /usr/local/lib/rex/package-licenses.sh
USER rex

FROM rocky AS rocky-antigravity
ARG ANTIGRAVITY_VERSION
LABEL org.opencontainers.image.title="Rex workspace (rocky-antigravity)" \
      io.anza-labs.license.antigravity="LicenseRef-Google-Antigravity" \
      io.anza-labs.license.antigravity.url="https://antigravity.google/terms/"
RUN bash /usr/local/lib/rex/install-tools.sh antigravity && sh /usr/local/lib/rex/package-licenses.sh
USER rex

FROM rocky AS rocky-pi
ARG PI_VERSION
LABEL org.opencontainers.image.title="Rex workspace (rocky-pi)" \
      io.anza-labs.license.pi="MIT" \
      io.anza-labs.license.pi.url="https://raw.githubusercontent.com/earendil-works/pi/${PI_VERSION}/LICENSE"
RUN bash /usr/local/lib/rex/install-tools.sh pi && sh /usr/local/lib/rex/package-licenses.sh
USER rex

FROM rocky AS rocky-opencode
ARG OPENCODE_VERSION
LABEL org.opencontainers.image.title="Rex workspace (rocky-opencode)" \
      io.anza-labs.license.opencode="MIT" \
      io.anza-labs.license.opencode.url="https://raw.githubusercontent.com/anomalyco/opencode/${OPENCODE_VERSION}/LICENSE"
RUN bash /usr/local/lib/rex/install-tools.sh opencode && sh /usr/local/lib/rex/package-licenses.sh
USER rex

FROM rocky AS rocky-crush
ARG CRUSH_VERSION
LABEL org.opencontainers.image.title="Rex workspace (rocky-crush)" \
      io.anza-labs.license.crush="FSL-1.1-MIT" \
      io.anza-labs.license.crush.url="https://raw.githubusercontent.com/charmbracelet/crush/${CRUSH_VERSION}/LICENSE.md"
RUN bash /usr/local/lib/rex/install-tools.sh crush && sh /usr/local/lib/rex/package-licenses.sh
USER rex

FROM rocky AS rocky-all
ARG CODEX_VERSION
ARG CLAUDE_CODE_VERSION
ARG ANTIGRAVITY_VERSION
ARG OPENCODE_VERSION
LABEL org.opencontainers.image.title="Rex workspace (rocky-all)" \
      io.anza-labs.license.codex="Apache-2.0" \
      io.anza-labs.license.codex.url="https://raw.githubusercontent.com/openai/codex/${CODEX_VERSION}/LICENSE" \
      io.anza-labs.license.claude-code="LicenseRef-Anthropic-Commercial" \
      io.anza-labs.license.claude-code.url="https://raw.githubusercontent.com/anthropics/claude-code/${CLAUDE_CODE_VERSION}/LICENSE.md" \
      io.anza-labs.license.antigravity="LicenseRef-Google-Antigravity" \
      io.anza-labs.license.antigravity.url="https://antigravity.google/terms/" \
      io.anza-labs.license.opencode="MIT" \
      io.anza-labs.license.opencode.url="https://raw.githubusercontent.com/anomalyco/opencode/${OPENCODE_VERSION}/LICENSE"
RUN bash /usr/local/lib/rex/install-tools.sh all && sh /usr/local/lib/rex/package-licenses.sh
USER rex
