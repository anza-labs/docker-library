#!/usr/bin/env bash
# Install one Rex coding CLI (or all) from upstream release artifacts.
# Dockerfile ARGs supply exact release tags; GitHub release metadata supplies
# the SHA-256 of the matching asset (never a digest for a different version).
set -euo pipefail

usage() {
  printf 'Usage: %s {codex|claude-code|antigravity|pi|opencode|crush|all}\n' "$0" >&2
  exit 2
}
[[ $# == 1 ]] || usage
case "$1" in codex|claude-code|antigravity|pi|opencode|crush|all) ;; *) usage ;; esac

: "${REX_TOOLS_BIN_DIR:=/usr/local/bin}"
: "${REX_TOOLS_LIB_DIR:=/opt/rex-tools}"
: "${REX_TOOLS_NOTICE_DIR:=/usr/local/share/rex-upstream-notices}"
: "${REX_TOOLS_LIBC:=}"
case "$(uname -m)" in x86_64|amd64) arch=x64; goarch=amd64; rustarch=x86_64 ;; aarch64|arm64) arch=arm64; goarch=arm64; rustarch=aarch64 ;; *) echo 'Rex tools: only linux/amd64 and linux/arm64 are supported' >&2; exit 1 ;; esac
[[ $(uname -s) == Linux ]] || { echo 'Rex tools: Linux only' >&2; exit 1; }
if [[ -z "$REX_TOOLS_LIBC" ]]; then
  if [[ -e /etc/alpine-release ]]; then REX_TOOLS_LIBC=musl; else REX_TOOLS_LIBC=glibc; fi
fi
case "$REX_TOOLS_LIBC" in glibc|musl) ;; *) echo 'REX_TOOLS_LIBC must be glibc or musl' >&2; exit 1 ;; esac

need() { command -v "$1" >/dev/null 2>&1 || { printf 'Rex tools: missing %s\n' "$1" >&2; exit 1; }; }
need curl; need tar; need sha256sum; need install; need mktemp; need jq
mkdir -p "$REX_TOOLS_BIN_DIR"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

require_tag() {
  local variable=$1 pattern=$2 value
  value=${!variable:-}
  [[ $value =~ $pattern ]] || { printf 'Rex tools: %s must be an exact release tag\n' "$variable" >&2; return 1; }
}

# GitHub's release asset digest is tied to both the requested tag and the
# precise archive name. Missing/ambiguous/unpublished digests fail closed.
release_digest() {
  local repo=$1 tag=$2 asset=$3 count
  curl -fLSs --retry 3 --output "$tmp/github-release.json" "https://api.github.com/repos/${repo}/releases/tags/${tag}"
  [[ $(jq -r '.tag_name' "$tmp/github-release.json") == "$tag" ]] || { echo 'GitHub release tag mismatch' >&2; return 1; }
  count=$(jq --arg asset "$asset" '[.assets[] | select(.name == $asset)] | length' "$tmp/github-release.json")
  [[ $count == 1 ]] || { printf 'No unique verified GitHub digest for %s at %s\n' "$asset" "$tag" >&2; return 1; }
  jq -er --arg asset "$asset" '.assets[] | select(.name == $asset) | .digest | select(type == "string" and test("^sha256:[0-9a-f]{64}$")) | sub("^sha256:"; "")' "$tmp/github-release.json"
}

upstream_notice() {
  local repo=$1 tag=$2 file=$3 tool=$4
  mkdir -p "$REX_TOOLS_NOTICE_DIR/$tool"
  curl -fLSs --retry 3 --output "$REX_TOOLS_NOTICE_DIR/$tool/$file" "https://raw.githubusercontent.com/$repo/$tag/$file"
  [[ -s $REX_TOOLS_NOTICE_DIR/$tool/$file ]]
}

# Extract only the expected executable, not arbitrary archive paths or scripts.
install_release() {
  local url=$1 digest=$2 binary=$3 entry=$4
  [[ $digest =~ ^[0-9a-f]{64}$ ]] || { echo "Missing pinned digest for $binary" >&2; return 1; }
  curl -fLSs --retry 3 --output "$tmp/release.tar.gz" "$url"
  printf '%s  %s\n' "$digest" "$tmp/release.tar.gz" | sha256sum -c -
  local matches=() member
  while IFS= read -r member; do
    case "$member" in "$entry"|"./$entry") matches+=("$member") ;; esac
  done < <(tar -tzf "$tmp/release.tar.gz")
  [[ ${#matches[@]} == 1 ]] || { printf 'Expected one %s executable in %s, found %s\n' "$entry" "$url" "${#matches[@]}" >&2; return 1; }
  tar -xOzf "$tmp/release.tar.gz" "${matches[0]}" > "$tmp/$binary"
  install -m 0755 "$tmp/$binary" "$REX_TOOLS_BIN_DIR/$binary"
  rm -f "$tmp/release.tar.gz" "$tmp/$binary"
}

install_pi_archive() {
  local digest=$1 url=$2 member
  curl -fLSs --retry 3 --output "$tmp/release.tar.gz" "$url"
  printf '%s  %s\n' "$digest" "$tmp/release.tar.gz" | sha256sum -c -
  # Pi ships runtime assets beside pi/pi; preserve its directory structure.
  while IFS= read -r member; do
    case "$member" in pi/*) ;; *) echo "Unexpected Pi archive member: $member" >&2; return 1 ;; esac
    case "$member" in *../*|*'/..') echo "Unsafe Pi archive member: $member" >&2; return 1 ;; esac
  done < <(tar -tzf "$tmp/release.tar.gz")
  tar -xzf "$tmp/release.tar.gz" -C "$tmp"
  [[ -f $tmp/pi/pi ]] || { echo 'Missing Pi executable' >&2; return 1; }
  mkdir -p "$REX_TOOLS_LIB_DIR"
  rm -rf "$REX_TOOLS_LIB_DIR/pi"
  mv "$tmp/pi" "$REX_TOOLS_LIB_DIR/pi"
  ln -sfn "$REX_TOOLS_LIB_DIR/pi/pi" "$REX_TOOLS_BIN_DIR/pi"
  rm -f "$tmp/release.tar.gz"
}

codex() {
  require_tag CODEX_VERSION '^rust-v[0-9]+\.[0-9]+\.[0-9]+([.-][A-Za-z0-9.-]+)?$'
  local asset="codex-${rustarch}-unknown-linux-musl.tar.gz" digest
  digest=$(release_digest openai/codex "$CODEX_VERSION" "$asset")
  install_release "https://github.com/openai/codex/releases/download/${CODEX_VERSION}/${asset}" "$digest" codex "codex-${rustarch}-unknown-linux-musl"
  upstream_notice openai/codex "$CODEX_VERSION" LICENSE codex
  upstream_notice openai/codex "$CODEX_VERSION" NOTICE codex
}
claude_code() {
  require_tag CLAUDE_CODE_VERSION '^v[0-9]+\.[0-9]+\.[0-9]+([.-][A-Za-z0-9.-]+)?$'
  local platform=$arch digest asset
  [[ $REX_TOOLS_LIBC == musl ]] && platform+=-musl
  asset="claude-linux-${platform}.tar.gz"
  digest=$(release_digest anthropics/claude-code "$CLAUDE_CODE_VERSION" "$asset")
  install_release "https://github.com/anthropics/claude-code/releases/download/${CLAUDE_CODE_VERSION}/${asset}" "$digest" claude claude
  upstream_notice anthropics/claude-code "$CLAUDE_CODE_VERSION" LICENSE.md claude-code
  curl -fLSs --retry 3 --output "$REX_TOOLS_NOTICE_DIR/claude-code/COMMERCIAL-TERMS.html" https://www.anthropic.com/legal/commercial-terms
  [[ -s $REX_TOOLS_NOTICE_DIR/claude-code/COMMERCIAL-TERMS.html ]]
}
antigravity() {
  require_tag ANTIGRAVITY_VERSION '^[0-9]+\.[0-9]+\.[0-9]+$'
  need sha512sum
  local platform="linux_${goarch}" version url digest
  [[ $REX_TOOLS_LIBC == musl ]] && platform+=_musl
  curl -fLSs --retry 3 --output "$tmp/manifest.json" "https://antigravity-cli-auto-updater-974169037036.us-central1.run.app/manifests/${platform}.json"
  version=$(jq -er '.version' "$tmp/manifest.json")
  [[ $version == "$ANTIGRAVITY_VERSION" ]] || { printf 'Antigravity official manifest version %s differs from requested %s; historical manifests are not available at this endpoint\n' "$version" "$ANTIGRAVITY_VERSION" >&2; return 1; }
  url=$(jq -er '.url' "$tmp/manifest.json")
  digest=$(jq -er '.sha512' "$tmp/manifest.json")
  # Official manifest points to a version+build-number object, not a mutable
  # latest alias. The build number is not derivable from the numeric version.
  local artifact_platform="linux-${arch}"
  [[ $arch == arm64 ]] && artifact_platform=linux-arm
  [[ $REX_TOOLS_LIBC == musl ]] && artifact_platform+=-musl
  local artifact_arch=$arch
  [[ $arch == arm64 ]] && artifact_arch=arm64
  local artifact_name="cli_linux_${artifact_arch}"
  [[ $REX_TOOLS_LIBC == musl ]] && artifact_name+=_musl
  [[ $url =~ ^https://storage\.googleapis\.com/antigravity-public/antigravity-cli/${ANTIGRAVITY_VERSION}-[0-9]+/${artifact_platform}/${artifact_name}\.tar\.gz$ && $digest =~ ^[0-9a-f]{128}$ ]] || { echo 'Unexpected Antigravity manifest' >&2; return 1; }
  curl -fLSs --retry 3 --output "$tmp/release.tar.gz" "$url"
  printf '%s  %s\n' "$digest" "$tmp/release.tar.gz" | sha512sum -c -
  tar -xOzf "$tmp/release.tar.gz" antigravity > "$tmp/agy"
  install -m 0755 "$tmp/agy" "$REX_TOOLS_BIN_DIR/agy"
  rm -f "$tmp/agy" "$tmp/release.tar.gz"
  mkdir -p "$REX_TOOLS_NOTICE_DIR/antigravity"
  curl -fLSs --retry 3 --output "$REX_TOOLS_NOTICE_DIR/antigravity/TERMS.html" https://antigravity.google/terms/
  [[ -s $REX_TOOLS_NOTICE_DIR/antigravity/TERMS.html ]]
}
pi() {
  require_tag PI_VERSION '^v[0-9]+\.[0-9]+\.[0-9]+([.-][A-Za-z0-9.-]+)?$'
  local version=${PI_VERSION#v}
  if [[ $REX_TOOLS_LIBC == musl ]]; then
    # Upstream standalone Linux assets do not advertise a musl build.
    need pnpm; need node
    export PNPM_HOME="$REX_TOOLS_BIN_DIR"
    export PATH="$PNPM_HOME:$PATH"
    node -e 'let [major,minor]=process.versions.node.split(".").map(Number);process.exit(major>22 || major===22 && minor>=19 ? 0 : 1)' || { echo 'Pi requires Node.js >=22.19' >&2; return 1; }
    mkdir -p "$REX_TOOLS_LIB_DIR/pi"
    pnpm --dir "$REX_TOOLS_LIB_DIR/pi" add --ignore-scripts "@earendil-works/pi-coding-agent@$version"
    pnpm --dir "$REX_TOOLS_LIB_DIR/pi" licenses list --json > "$tmp/npm-licenses.json"
    jq -er 'to_entries[] | .key as $license | .value[] | [.name, (.versions | join(",")), $license, ("https://www.npmjs.com/package/" + .name)] | @tsv' "$tmp/npm-licenses.json" > /usr/share/doc/rex-workspace/npm-packages.tsv
    ln -sfn "$REX_TOOLS_LIB_DIR/pi/node_modules/@earendil-works/pi-coding-agent/dist/bundle/cli.js" "$REX_TOOLS_BIN_DIR/pi"
    upstream_notice earendil-works/pi "$PI_VERSION" LICENSE pi
    return
  fi
  local digest asset="pi-linux-${arch}.tar.gz"
  digest=$(release_digest earendil-works/pi "$PI_VERSION" "$asset")
  install_pi_archive "$digest" "https://github.com/earendil-works/pi/releases/download/${PI_VERSION}/${asset}"
  upstream_notice earendil-works/pi "$PI_VERSION" LICENSE pi
}
opencode() {
  require_tag OPENCODE_VERSION '^v[0-9]+\.[0-9]+\.[0-9]+([.-][A-Za-z0-9.-]+)?$'
  local platform=$arch digest asset
  [[ $REX_TOOLS_LIBC == musl ]] && platform+=-musl
  asset="opencode-linux-${platform}.tar.gz"
  digest=$(release_digest anomalyco/opencode "$OPENCODE_VERSION" "$asset")
  install_release "https://github.com/anomalyco/opencode/releases/download/${OPENCODE_VERSION}/${asset}" "$digest" opencode opencode
  upstream_notice anomalyco/opencode "$OPENCODE_VERSION" LICENSE opencode
}
crush() {
  require_tag CRUSH_VERSION '^v[0-9]+\.[0-9]+\.[0-9]+([.-][A-Za-z0-9.-]+)?$'
  local platform=$arch digest asset version=${CRUSH_VERSION#v}
  [[ $arch == x64 ]] && platform=x86_64
  asset="crush_${version}_Linux_${platform}.tar.gz"
  digest=$(release_digest charmbracelet/crush "$CRUSH_VERSION" "$asset")
  install_release "https://github.com/charmbracelet/crush/releases/download/${CRUSH_VERSION}/${asset}" "$digest" crush "crush_${version}_Linux_${platform}/crush"
  upstream_notice charmbracelet/crush "$CRUSH_VERSION" LICENSE.md crush
}

case "$1" in
  codex) codex ;; claude-code) claude_code ;; antigravity) antigravity ;;
  pi) pi ;; opencode) opencode ;; crush) crush ;;
  all) codex; claude_code; antigravity; opencode ;;
esac
