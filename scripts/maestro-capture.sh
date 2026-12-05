#!/bin/bash
# Real-simulator screenshots of components with Maestro (IOS-4997): Liquid Glass and native controls
# that off-screen snapshots cannot draw.
#   scripts/maestro-capture.sh <sim-udid> <zuper|native> <light|dark|accessibility> Button Switch …
# Output: /tmp/zsw-maestro/<iOS major>/<variant>/<mode>/<Component>-p<N>.png
set -e
cd "$(dirname "$0")/.."
SIM=$1; VARIANT=$2; MODE=$3; shift 3
export PATH="$HOME/.maestro/bin:$PATH"
OS=$(xcrun simctl list devices | grep "$SIM" >/dev/null && xcrun simctl getenv "$SIM" SIMULATOR_RUNTIME_VERSION 2>/dev/null | cut -d. -f1)
OUT=/tmp/zsw-maestro/iOS${OS}/$VARIANT/$MODE
mkdir -p "$OUT"

xcrun simctl boot "$SIM" 2>/dev/null || true
xcrun simctl bootstatus "$SIM" -b >/dev/null
APP=$(find $HOME/Library/Caches/zsw-gallery/Build/Products -name ZuperGallery.app -path "*iphonesimulator*" | head -1)
xcrun simctl install "$SIM" "$APP"
xcrun simctl status_bar "$SIM" override --time "9:41" --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3
case $MODE in
  dark) xcrun simctl ui "$SIM" appearance dark; xcrun simctl ui "$SIM" content_size large ;;
  accessibility) xcrun simctl ui "$SIM" appearance light; xcrun simctl ui "$SIM" content_size accessibility-extra-large ;;
  *) xcrun simctl ui "$SIM" appearance light; xcrun simctl ui "$SIM" content_size large ;;
esac

for C in "$@"; do
  rm -f "$OUT/$C"-p*.png
  maestro --device "$SIM" test --test-output-dir "$OUT/.run" -e COMPONENT="$C" -e VARIANT="$VARIANT" Gallery/maestro/capture.yaml >/dev/null 2>&1 \
    && find "$OUT/.run" -name "$C-p*.png" -exec mv {} "$OUT/" \; && echo "ok   $C $(ls "$OUT/$C"-p*.png 2>/dev/null | wc -l | tr -d ' ') pages" || echo "FAIL $C"
done
xcrun simctl ui "$SIM" content_size large
