#!/bin/bash
# Builds the Claude desktop / claude.ai plugin "Zuper native design" as a ZIP to upload (the organisation installs it as
# a plugin: Settings > Plugins). Bundles DESIGN.md and components.json (the exact per-component rules) so it works
# without the repo. Layout (same as the installed v2, so an upload updates it):
#   .claude-plugin/plugin.json
#   skills/zuper-native-design/SKILL.md, DESIGN.md, components.json
#   scripts/package-desktop-skill.sh [out-dir]      (default: ~/Downloads)
# Re-run and re-upload whenever DESIGN.md, Docs/guide/components.json or Docs/claude-desktop-skill/SKILL.md changes.
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)
OUT=${1:-$HOME/Downloads}
VERSION=$(git -C "$ROOT" describe --tags --abbrev=0 --match "[0-9]*")
PLUGIN=zuper-native-design   # plugin name and skill folder; the skill's name: in SKILL.md is zuper-ios-native-design
TMP=$(mktemp -d)
mkdir -p "$TMP/.claude-plugin" "$TMP/skills/$PLUGIN"
cp "$ROOT/Docs/claude-desktop-skill/SKILL.md" "$TMP/skills/$PLUGIN/SKILL.md"
cp "$ROOT/DESIGN.md" "$TMP/skills/$PLUGIN/DESIGN.md"
cp "$ROOT/Docs/guide/components.json" "$TMP/skills/$PLUGIN/components.json"
DESC=$(python3 -c "import re,sys;print(re.search(r'^description: (.*)$', open(sys.argv[1]).read(), re.M).group(1))" "$ROOT/Docs/claude-desktop-skill/SKILL.md")
python3 -c "import json,sys;print(json.dumps({'name':sys.argv[1],'version':sys.argv[2],'description':sys.argv[3]},indent=2))" "$PLUGIN" "$VERSION" "$DESC" > "$TMP/.claude-plugin/plugin.json"
ZIP="$OUT/Zuper native design-$VERSION.zip"
rm -f "$ZIP"
(cd "$TMP" && zip -qr "$ZIP" .claude-plugin skills)
rm -rf "$TMP"
echo "$ZIP"
