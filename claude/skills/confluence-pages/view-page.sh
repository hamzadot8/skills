#!/usr/bin/env bash
# Usage: view-page.sh <out-dir> <pdf-url-file>...
# Each file holds one exportConfluenceContent downloadUrl and is named <page id>.url.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
out="$1"; shift
mkdir -p "$out"
[[ "$here/pdf-to-png" -nt "$here/pdf-to-png.swift" ]] || swiftc -O "$here/pdf-to-png.swift" -o "$here/pdf-to-png"
for f in "$@"; do
  id="$(basename "$f" .url)"
  curl -fsSL -o "$out/$id.pdf" "$(tr -d '[:space:]' < "$f")"
  "$here/pdf-to-png" "$out/$id.pdf"
done
