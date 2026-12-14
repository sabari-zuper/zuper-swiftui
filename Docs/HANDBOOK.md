# Zuper design system handbook

One page for everyone: what was built in zuper-swiftui 4.0 (Linear IOS-4997), where everything lives, and how
to use and maintain it from now on.

## 1. What we built

**zuper-swiftui 4.0** gives every component two looks:

| Variant | What it looks like | How to get it |
|---|---|---|
| `.zuper` (default) | The Zuper look the app has today (3.0.13), unchanged pixel for pixel. | Nothing to do. |
| `.native` | Apple's own controls, text styles and colours; Liquid Glass on iOS 26 / 27. Matches Apple to within about 1 pt. | `.zuperVariant(.native)` once on a screen. |

```swift
JobDetailScreen()
    .zuperVariant(.native)   // every Zuper component inside follows Apple's iOS 26 / 27 look
```

What changed in 4.0:

- **Native variant for all 27 components**, each one measured against the Apple control it copies on iOS 27,
  26 and 17, in light, dark and the largest text size, and tested on a real iPhone.
- **Colours, in both variants:** status colours (green, red, orange, ...) and greys are now iOS's own, so they
  adapt to dark mode and meet contrast (text ≥ 4.5:1). Blue = tappable text and selection, brand colour =
  buttons, green = switches.
- **Accessibility:** VoiceOver labels match Apple's, toasts are announced, progress bars read their percentage.
- **Removed** (0 uses in the app): TextLink, Tile, TileGroup, HorizontalScroll, Tag, TagGroup, Tabs.
- **Deprecated** (still work, warnings in the app): Heading → `Text` + `.isHeader`, Illustration → `Image`,
  NotificationBadge → `Badge`, `isSelectable` → `.textSelection(.enabled)`.

Releases: **4.0.0** (code), **4.0.1** and **4.0.2** (docs only).

## 2. Where everything is

| What | Where | For |
|---|---|---|
| **Online guide** | https://sabari-zuper.github.io/zuper-swiftui/ | Everyone. One page per component: when to use it, do / don't, specs, code, light / dark / large text, Apple comparison, what VoiceOver says. Also typography, colour and the colour comparison (3.0.13 → 4.0). |
| **DESIGN.md** | repo root, and https://sabari-zuper.github.io/zuper-swiftui/DESIGN.md | Designers and AI tools. Every token (colours light and dark, text styles, spacing, radii), the component table and checkable do / don't rules. |
| **Agent skill** (repo) | `.agents/skills/zuper-native-design/SKILL.md` (+ `.claude/skills/` link) | Claude Code / Codex working in this repo. |
| **Agent skill** (app) | Zuper-iOS: `.agents/skills/zuper-native-design/` | Claude Code working in the app. Reads DESIGN.md for the exact version the app uses. |
| **Claude desktop / claude.ai skill** | `Docs/claude-desktop-skill/SKILL.md`, packaged by `scripts/package-desktop-skill.sh` | Anyone designing or asking about Zuper screens in Claude chat. Bundles DESIGN.md and components.json (re-package and re-upload after each release). |
| **Follow-ups** | `Docs/FOLLOWUPS.md` (F1–F40) | Remaining work and decisions still open. |
| **Device checklist** | `Docs/DEVICE-CHECKLIST.md` | What to check on a real iPhone before a release. |
| **Gallery app** | `Gallery/` | Every component, both variants, on a simulator or iPhone. |

## 3. How to use it

### Developers (Zuper iOS app)

1. **New or reworked screen:** add `.zuperVariant(.native)` on the screen.
2. **Pick the component:** presentation and structure stay plain SwiftUI (`.sheet`, `.alert`,
   `.confirmationDialog`, `.contextMenu`, `.searchable`, `List`, `Form`, segmented `Picker`). Everything else is
   a Zuper component: `Card`, `ListChoice`, `KeyValue`, `InputField`, `DropDown`, `Collapse`, `Button`,
   `ButtonLink`, `Switch`, `Checkbox`, `Radio`, `Text`, `ZText`, `Icon`, `Separator`, `Badge`, `BadgeList`,
   `Timeline`, `Progress`, `Alert`, `Dialog`, `Toast`, `EmptyState`, `Skeleton`.
3. **Colours by role, never hex:** buttons = brand; tappable text = blue; switches = green; status text =
   `…Dark` tokens; secondary text = `.inkNormal`.
4. **Text:** Apple text styles only (`Text(title, size: .body)`), sentence case, headings get `.isHeader`.
5. **Check before the PR:** light, dark, the largest accessibility text size, VoiceOver on the main actions.
6. **Ask Claude Code:** the app skill loads automatically for UI work ("make this screen native", "which
   component for ...").

### Designers and product

- Open the **online guide** for any component; the "Compared with Apple" section shows exactly what users will see.
- In **Claude desktop**, with the skill on, ask for screens or reviews: *"Design a native Zuper job detail
  screen"*, *"Review this screenshot against the Zuper design system"*.
- Hand **DESIGN.md** to any AI design tool that supports the format; it holds every token and rule.

### Claude desktop skill: install or update

1. In zuper-swiftui: `scripts/package-desktop-skill.sh` → `~/Downloads/zuper-native-design.zip`.
2. Claude desktop → **Settings → Customize → Skills → + Add → Upload a skill** → choose the ZIP, toggle on.
3. For the whole Zuperinc organisation, an **Owner** uploads the same ZIP in Organization settings → Skills.
   Share it once the app is on 4.0.x, so suggestions match what the app can build.
4. Re-upload after DESIGN.md changes (same name replaces the old one).

## 4. Changing the design system

1. **Change the component** in `Sources/Zuper/Components/`. Both variants live in the same file.
2. **Prove it:** `scripts/gallery.sh` (snapshots; any changed `.zuper` pixel fails), and for native compare with
   the Apple control in the Gallery app (`scripts/audit-capture.sh`). Check iOS 27, 26 and 17, light, dark and
   the largest text size.
3. **Document it:** update `Docs/guide/components.json` / `meta.json`, run `python3 scripts/build-docs.py`;
   update DESIGN.md (`npx @google/design.md lint DESIGN.md` must show 0 / 0) and the skill if a rule changed.
4. **Release:** PR to `main` → merge → tag (`4.0.x` patch for fixes and docs, minor for new API, major for
   removals). The guide republishes automatically on merge.
5. **Tell people:** comment on the Linear ticket; re-upload the Claude desktop skill if DESIGN.md changed.

Rules that keep it safe: remove an API only when the app has 0 uses (otherwise deprecate first); never copy
zuper-swiftui code or DESIGN.md into the app (the app reads the resolved version).

## 5. What's next

1. **App update to 4.0.2:** version bump, deprecation fixes (Heading, isSelectable, Illustration,
   NotificationBadge), `ZSwitch` → `Switch`, iOS 17 icon fix, status text colours, then the app PR.
2. **Device check** of key app screens in light and dark before the app release (F40).
3. **Share the skill** with the Zuperinc organisation after the app update.
4. **Follow-up tickets** from `Docs/FOLLOWUPS.md` once approved.
5. **Native custom fields V2** on every detail screen (view only).
6. Later: native becomes the default (F17), deprecated APIs are removed (F3).
