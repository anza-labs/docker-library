#!/bin/sh
# Install the pinned Superlogical Rex Linux release, not the unrelated Perl (R)?ex.
set -eu

: "${VERSION:?VERSION must be set to the pinned Rex version}"

case "$(uname -m)" in
    x86_64|amd64) arch=amd64 ;;
    aarch64|arm64) arch=arm64 ;;
    *) printf 'Unsupported Rex architecture: %s\n' "$(uname -m)" >&2; exit 1 ;;
esac

# The vendor publishes a separate dynamically linked musl build for Alpine.
if [ -f /etc/alpine-release ]; then
    filename="rex-linux-$arch-musl.tar.gz"
    libc=musl
else
    filename="rex-linux-$arch.tar.gz"
    libc=''
fi

metadata_url=https://blob.superlogical.com/api/releases/rex/stable
tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT HUP INT TERM
curl -fsSL --retry 3 "$metadata_url" -o "$tmpdir/metadata.json"

# This endpoint currently publishes only the latest stable manifest. Never use
# its artifacts for a different VERSION (including an older, still pinned build).
if ! jq -e --arg version "$VERSION" \
    '.schemaVersion == 1 and .product == "rex" and .channel == "stable" and .version == $version' \
    "$tmpdir/metadata.json" >/dev/null; then
    printf 'Rex stable metadata does not describe requested VERSION=%s\n' "$VERSION" >&2
    exit 1
fi

# Require exactly one matching, checksum-bearing archive with the vendor's
# immutable commit URL. Reject malformed or ambiguous metadata before download.
if ! artifact=$(jq -er --arg arch "$arch" --arg filename "$filename" --arg libc "$libc" '
    .commit as $commit
    | select($commit | type == "string" and test("^[a-f0-9]{40}$"))
    | [.artifacts[]
        | select(.os == "linux" and .arch == $arch and .filename == $filename
            and (.libc // "") == $libc
            and (.sha256 | type == "string" and test("^[a-f0-9]{64}$"))
            and .downloadUrl == ("https://blob.superlogical.com/download/rex/stable/" + $commit + "/" + $filename))]
    | select(length == 1)
    | .[0] | [.downloadUrl, .sha256] | @tsv
' "$tmpdir/metadata.json"); then
    printf 'No unique verified Rex archive for %s (%s) in official metadata\n' "$filename" "$VERSION" >&2
    exit 1
fi
tab=$(printf '\t')
url=${artifact%%"$tab"*}
checksum=${artifact#*"$tab"}
curl -fsSL --retry 3 "$url" -o "$tmpdir/$filename"
printf '%s  %s\n' "$checksum" "$tmpdir/$filename" | sha256sum -c -
tar -xzf "$tmpdir/$filename" -C "$tmpdir" rex
install -m 0755 "$tmpdir/rex" /usr/local/bin/rex
/usr/local/bin/rex version
