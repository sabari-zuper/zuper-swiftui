# Snapshot gallery

`GalleryTests` renders every component's own preview states (`<Component>Previews.snapshot`) in light,
dark and accessibility text size, once per variant (`.zuper`, `.native`). Images are under
`__Snapshots__/iOS<major>/<variant>/test_<Component>.<mode>.png`.

Run (compare against the recorded images; any changed pixel fails):

    xcodebuild test -scheme Zuper-Package \
      -destination 'platform=iOS Simulator,name=iPhone 17 Pro,OS=26.5' \
      -only-testing:SnapshotTests

Re-record after an intended visual change (never to make a `.zuper` failure go away):

    TEST_RUNNER_SNAPSHOT_RECORD=1 xcodebuild test … 

The `.zuper` images were recorded on 3.0.13 (`628ce8d`) before any variant work, so a passing run proves
the default look is unchanged. Run on an iOS 26.5 and an iOS 17.5 simulator. The width is fixed per OS (402 pt on iOS 26, 375 pt on iOS 17), so the device model does not matter.

## Simulators

Run on dedicated simulators with English (US) as the only preferred language (`scripts/gallery.sh` defaults). A second
language such as Hindi makes iOS 27 use taller line heights for all text, so every image would change.
