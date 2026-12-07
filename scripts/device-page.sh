#!/bin/bash
# Opens a Gallery audit page on a connected iPhone (device checklist, Docs/DEVICE-CHECKLIST.md).
#   scripts/device-page.sh <Page> [zuper|apple] [device-udid]
#   e.g. scripts/device-page.sh List zuper      scripts/device-page.sh Alert apple
# Pages: List, Checks, Alert, Disclosure, Picks, Form, Inline, Toasts, Switches, Buttons, Rows, Sections.
# Install first: xcodebuild … -destination id=<udid> DEVELOPMENT_TEAM=L52QW66ZHZ -allowProvisioningUpdates build,
# then xcrun devicectl device install app --device <udid> ZuperGallery.app
set -e
PAGE=${1:?page}; SIDE=${2:-zuper}
DEVICE=${3:-$(xcrun devicectl list devices 2>/dev/null | grep -E 'available \(paired\)|connected' | grep physical | grep -oE '[0-9A-F]{8}-[0-9A-F]{16}' | head -1)}
xcrun devicectl device process launch --device "$DEVICE" --terminate-existing com.zuper.designsystem.gallery -- -audit "$PAGE" -side "$SIDE"
