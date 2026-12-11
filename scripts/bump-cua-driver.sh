#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
file=Casks/cua-driver.rb

release="$(gh api 'repos/trycua/cua/releases?per_page=100' \
  --jq '[.[] | select(.draft | not) | select(.tag_name | test("^cua-driver-rs-v[0-9]+(\\.[0-9]+)+$"))]
        | sort_by(.created_at) | last // empty')"
version="$(jq -r '.tag_name // empty | ltrimstr("cua-driver-rs-v")' <<<"$release")"
if [[ ! "$version" =~ ^[0-9]+(\.[0-9]+)+$ ]]; then
  echo "no stable release found for cua-driver" >&2
  exit 1
fi
current="$(sed -nE 's/^  version "([^"]+)"$/\1/p' "$file")"
if [[ "$current" == "$version" ]]; then
  echo "cua-driver is up to date ($current)"
  exit 0
fi

asset="cua-driver-rs-$version-darwin-arm64.tar.gz"
sha="$(jq -r --arg n "$asset" \
  '.assets[] | select(.name == $n) | .digest | ltrimstr("sha256:")' <<<"$release")"
if [[ ! "$sha" =~ ^[0-9a-f]{64}$ ]]; then
  echo "missing sha256 for $asset" >&2
  exit 1
fi

sed -i.bak -E "s/^  version \"[^\"]+\"$/  version \"$version\"/" "$file"
sed -i.bak -E "s/^  sha256 \"[0-9a-f]{64}\"/  sha256 \"$sha\"/" "$file"
rm -f "$file.bak"

grep -q "\"$version\"" "$file" && grep -q "\"$sha\"" "$file" || {
  echo "failed to rewrite $file" >&2
  exit 1
}
echo "cua-driver: $current -> $version"
if [[ -n "${GITHUB_OUTPUT:-}" ]]; then
  echo "version=cua-driver to $version" >>"$GITHUB_OUTPUT"
fi
