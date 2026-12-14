#!/bin/bash
# Builds the Claude desktop / claude.ai version of the zuper-native-design skill as a ZIP to upload
# (Customize > Skills > + Add, or Settings > Capabilities > Skills). Bundles DESIGN.md and components.json (the exact
# per-component rules) so it works without the repo.
#   scripts/package-desktop-skill.sh [out-dir]      (default: ~/Downloads)
# Re-run and re-upload whenever DESIGN.md, Docs/guide/components.json or Docs/claude-desktop-skill/SKILL.md changes
# (same name replaces the old one).
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)
OUT=${1:-$HOME/Downloads}
TMP=$(mktemp -d)
mkdir -p "$TMP/zuper-native-design"
cp "$ROOT/Docs/claude-desktop-skill/SKILL.md" "$TMP/zuper-native-design/SKILL.md"
cp "$ROOT/DESIGN.md" "$TMP/zuper-native-design/DESIGN.md"
cp "$ROOT/Docs/guide/components.json" "$TMP/zuper-native-design/components.json"
rm -f "$OUT/zuper-native-design.zip"
(cd "$TMP" && zip -qr "$OUT/zuper-native-design.zip" zuper-native-design)
rm -rf "$TMP"
echo "$OUT/zuper-native-design.zip"
