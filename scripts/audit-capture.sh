#!/bin/bash
# Native audit captures (IOS-4997): each audit page built with pure Apple SwiftUI and with Zuper .native.
#   scripts/audit-capture.sh <sim-udid> [pages…]   (default: every page)
# Output: /tmp/zsw-audit/iOS<major>/<mode>/<Page>-<apple|zuper>.png
set -e
SIM=$1; shift
PAGES=${*:-"List Form Disclosure Controls Text Empty Alert"}
OS=$(xcrun simctl getenv "$SIM" SIMULATOR_RUNTIME_VERSION | cut -d. -f1)
APP=$(find $HOME/Library/Caches/zsw-gallery/Build/Products -name ZuperGallery.app -path "*iphonesimulator*" | head -1)
xcrun simctl boot "$SIM" 2>/dev/null || true
xcrun simctl bootstatus "$SIM" -b >/dev/null
xcrun simctl install "$SIM" "$APP"
xcrun simctl status_bar "$SIM" override --time "9:41" --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3
for MODE in light dark accessibility; do
  OUT=/tmp/zsw-audit/iOS$OS/$MODE; mkdir -p "$OUT"
  case $MODE in
    dark) xcrun simctl ui "$SIM" appearance dark; xcrun simctl ui "$SIM" content_size large ;;
    accessibility) xcrun simctl ui "$SIM" appearance light; xcrun simctl ui "$SIM" content_size accessibility-extra-large ;;
    *) xcrun simctl ui "$SIM" appearance light; xcrun simctl ui "$SIM" content_size large ;;
  esac
  for P in $PAGES; do
    for SIDE in apple zuper; do
      xcrun simctl terminate "$SIM" com.zuper.designsystem.gallery 2>/dev/null || true
      xcrun simctl launch "$SIM" com.zuper.designsystem.gallery -audit "$P" -side "$SIDE" >/dev/null
      sleep 3
      xcrun simctl io "$SIM" screenshot "$OUT/$P-$SIDE.png" >/dev/null 2>&1
    done
  done
done
xcrun simctl ui "$SIM" appearance light; xcrun simctl ui "$SIM" content_size large
echo "iOS$OS: $(find /tmp/zsw-audit/iOS$OS -name '*.png' | wc -l | tr -d ' ') screenshots"
