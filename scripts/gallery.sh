#!/bin/bash
# Snapshot gallery on iOS 27.2 + iOS 26.5 + iOS 17.5 (IOS-4997).
#   scripts/gallery.sh                 compare every variant (any changed pixel fails)
#   scripts/gallery.sh native          re-record .native, then compare everything
#   scripts/gallery.sh native Collapse only one component (test_Collapse)
set -o pipefail
cd "$(dirname "$0")/.."
MODE=${1:-compare}
ONLY=${2:+/test_$2}
IOS26=${IOS26_SIM:-0643310C-F055-4409-AE12-95212E51F3D4}
IOS17=${IOS17_SIM:-5C1CA5CF-8AF3-44F8-BE4B-82C3A205E3B8}
# Dedicated snapshot simulators, English (US) only: a second preferred language such as Hindi makes iOS 27 use
# taller line heights for all text, so a shared simulator can change every image (review 16/33).
IOS27=${IOS27_SIM:-1F364EC0-7F81-4263-94D4-685AC49A8B9D}
status=0
run() {
  xcodebuild test -scheme Zuper-Package -destination "platform=iOS Simulator,id=$1" \
    -only-testing:"SnapshotTests/GalleryTests$ONLY" -derivedDataPath $HOME/Library/Caches/zsw-dd 2>&1 |
    grep -E "error:|\] .*(failed|Snapshot)|Executed .* tests|TEST (SUCCEEDED|FAILED)" | sort -u | tail -40
}
for sim in "$IOS27" "$IOS26" "$IOS17"; do
  echo "== $sim"
  if [ "$MODE" = native ]; then TEST_RUNNER_SNAPSHOT_RECORD_NATIVE=1 run "$sim" >/dev/null; fi
  run "$sim" || status=1
done
exit $status
