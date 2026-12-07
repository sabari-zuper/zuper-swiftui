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

**Start here: [`Docs/HANDBOOK.md`](Docs/HANDBOOK.md)**: what 4.0 changed, where everything is, and how to use
and maintain it (developers, designers, AI skills).

## Guide

**Online: https://sabari-zuper.github.io/zuper-swiftui/** (published from `main` by `.github/workflows/pages.yml`).
Locally, open **`Docs/site/index.html`** in a browser: principles, getting started, foundations (typography, colour,
layout, Liquid Glass, accessibility), testing, how to add or change a component without drift, the decision
log, and one page per component (Apple equivalent, when to use it, do / don't, code, light / dark /
accessibility images).

Rebuild it after changing `Docs/guide/components.json` or `Docs/guide/meta.json`: `python3 scripts/build-docs.py`.

## For designers and AI agents

- **`DESIGN.md`**: the native variant's tokens (colours, text styles, spacing, radii, component tokens) and
  checkable do / don't rules, in Google's [DESIGN.md](https://github.com/google-labs-code/design.md) format.
  Lint: `npx @google/design.md lint DESIGN.md` (0 errors, 0 warnings).
- **`.agents/skills/zuper-native-design/SKILL.md`** (also linked from `.claude/skills/`): the workflow and the
  decisions behind them (picking a component, colour roles, proving parity with Apple, documenting a change).

## Testing

- `scripts/gallery.sh`: snapshot gallery of every component's preview states, both variants, light / dark /
  accessibility, iOS 26.5 + 17.5. The `.zuper` images are the 3.0.13 baseline: any changed pixel fails.
- `scripts/maestro-capture.sh` + the `Gallery/` app: real-simulator screenshots for Liquid Glass and system
  controls (which off-screen snapshots cannot draw).

See `Tests/SnapshotTests/README.md` and the Testing page of the guide.
