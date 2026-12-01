# Zuper Design System (zuper-swiftui)

SwiftUI components for the Zuper iOS app. Every component has two variants:

- **`.zuper`** (default): the Zuper look, unchanged from 3.0.13.
- **`.native`**: Apple's own controls, system text styles, semantic colours and, on iOS 26, Liquid Glass,
  following the iOS 26 Human Interface Guidelines.

Opt a screen in with one line; every Zuper component inside follows it:

```swift
MyScreen()
    .zuperVariant(.native)
```

## Guide

Open **`Docs/site/index.html`** in a browser: principles, getting started, foundations (typography, colour,
layout, Liquid Glass, accessibility), testing, how to add or change a component without drift, the decision
log, and one page per component (Apple equivalent, when to use it, do / don't, code, light / dark /
accessibility images).

Rebuild it after changing `Docs/guide/components.json`: `python3 scripts/build-docs.py`.

## Testing

- `scripts/gallery.sh`: snapshot gallery of every component's preview states, both variants, light / dark /
  accessibility, iOS 26.5 + 17.5. The `.zuper` images are the 3.0.13 baseline: any changed pixel fails.
- `scripts/maestro-capture.sh` + the `Gallery/` app: real-simulator screenshots for Liquid Glass and system
  controls (which off-screen snapshots cannot draw).

See `Tests/SnapshotTests/README.md` and the Testing page of the guide.
