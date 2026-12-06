#!/usr/bin/env bash
# Builds Provisioner-<version>.zip with Provisioner/ as the addon root.
# Usage: scripts/package.sh <version> [output-dir]
# Run from the repo root. The version replaces @project-version@ in the TOC and Lua files.
set -euo pipefail

version="${1:?usage: scripts/package.sh <version> [output-dir]}"
out="${2:-dist}"
addon="Provisioner"

if [ ! -f "$addon/$addon.toc" ]; then
  echo "error: run from the repo root ($addon/$addon.toc not found)" >&2
  exit 1
fi

stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT

# Copy the addon folder, leaving out anything that is not for the client.
cp -R "$addon" "$stage/$addon"
find "$stage/$addon" \( -name 'spec' -o -name 'specs' -o -name 'test' -o -name 'tests' \
  -o -name '*_spec.lua' -o -name '.*' \) -prune -exec rm -rf {} +

# Ship the licence with the addon (GPL-3.0; the curated data comes from
# ForeverDB, which is GPL-3.0 too).
cp LICENSE "$stage/$addon/LICENSE.txt"

# Stamp the version.
find "$stage/$addon" -type f \( -name '*.toc' -o -name '*.lua' \) \
  -exec sed -i "s/@project-version@/${version}/g" {} +

if grep -rq '@project-version@' "$stage/$addon"; then
  echo "error: @project-version@ left unreplaced" >&2
  exit 1
fi

mkdir -p "$out"
zip_path="$(cd "$out" && pwd)/${addon}-${version}.zip"
rm -f "$zip_path"
(cd "$stage" && zip -qr -X "$zip_path" "$addon")
echo "$zip_path"
