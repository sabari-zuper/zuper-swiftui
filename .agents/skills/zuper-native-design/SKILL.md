---
name: zuper-native-design
description: Build, review or change iOS UI with the Zuper design system's native variant (`.zuperVariant(.native)`), so screens match Apple's iOS 26 / 27 controls pixel for pixel. Use whenever you write or review a SwiftUI screen that uses Zuper components, add or change a Zuper component, compare a component with Apple's control, pick a colour, font, spacing or radius for an iOS screen, or decide between a Zuper component and a SwiftUI control. Also use for "make it native", "match Apple", "HIG", "custom fields V2" and design-system review tasks.
---

# Zuper native design

The values (colours, text styles, spacing, radii, component tokens) live in `DESIGN.md` at the zuper-swiftui repo
root. Read it first. This skill is the workflow and the decisions behind the values.

## 1. Pick the component

Walk this list top to bottom and stop at the first match:

1. **Presentation / structure**: use SwiftUI directly, never wrap: `.sheet`, `.alert`, `.confirmationDialog`,
   `.contextMenu`, `.searchable`, `List`, `Form`, `NavigationLink`, segmented `Picker` (2-3 options).
2. **A Zuper component exists**: use it (`Card`, `ListChoice`, `KeyValue`, `InputField`, `DropDown`, `Collapse`,
   `Button`, `ButtonLink`, `Switch`, `Checkbox`, `Radio`, `Text`, `ZText`, `Icon`, `Separator`, `Badge`,
   `BadgeList`, `Timeline`, `Progress`, `Alert`, `Dialog`, `Toast`, `EmptyState`, `Skeleton`).
3. **Not covered**: build it from Zuper components plus system values (`NativeMetrics`, text styles, semantic
   colours). Don't add a raw SwiftUI control and don't hard-code numbers. Record the gap in `Docs/FOLLOWUPS.md`.

Removed in 4.0.0, so don't use them: `TextLink`, `Tile`, `TileGroup`, `HorizontalScroll`, `Tag`, `TagGroup`,
`Tabs`. Deprecated (use the replacement): `Heading` → `Text` + `.isHeader`; `isSelectable` →
`.textSelection(.enabled)`; `Illustration` → `Image`; `NotificationBadge` → `Badge`.

## 2. Apply the rules

Colour:

- **Brand (Product Normal)** = buttons only (B1). No `.accent` style.
- **System blue** = tappable text and selection: links, phone and email values, action rows, checkmarks, Checkbox
  and Radio, the cursor (C2, N5, N6). Non-tappable text is never blue. The app's root tint is `.productNormal`, so
  set blue explicitly (`.tint(nil)` or `Color(.systemBlue)`).
- **System green** = Switch, both variants (S1).
- Text contrast ≥ 4.5:1 in light and dark (A1).

Layout:

- Group rows in `Card(header:footer:)` (N2). Messages and errors go in the footer. Never write a `Text` above or
  below a card as its title.
- Separate rows with `Separator().padding(NativeMetrics.rowSeparatorInsets)`, never `Divider()`.
- Row heights, insets, margins, radii: `NativeMetrics` only.
- Content buttons are bordered, never glass (N4). Glass is for bars and floating controls only.

Text:

- Always pass `size:` to `Text` (default `.subheadline`). `.font` and `.foregroundColor` on a Zuper `Text` are
  ignored.
- Sentence case. Never uppercase yourself.

Accessibility:

- Icon-only controls need an `accessibilityLabel`. Status is never colour alone.
- Check accessibility text sizes: rows stack label above value, as Apple's do.

## 3. Prove it matches Apple (component work)

A component is not done until it has been compared with Apple's control on a simulator:

1. Add or extend an audit page in `Gallery/Sources/AuditPages.swift` with an `apple` side (real SwiftUI control)
   and a `zuper` side (the Zuper component in `.native`), same content.
2. Capture: `scripts/audit-capture.sh <sim> <Page>` on iOS 27.2 (the "ZDS Snapshots" simulator, English only),
   26.5 and 17.5, in light, dark and accessibility XL.
3. Diff: `scripts/audit-pair.py` (and `audit-rows.py` / `audit-cards.py` for rows and sections). Target on
   iOS 26 / 27: identical, or within 1 pt with the reason written down. iOS 17 / 18: works and looks right (P1).
4. Fix differences in the component or `NativeMetrics`, never by special-casing the audit page.
5. Re-record the `.zuper` snapshot only if a documented decision changes it; otherwise the `.zuper` default must
   stay pixel-identical (snapshot test).
6. Check every option the app actually uses: grep the app read-only, don't build the shared app worktree.

## 4. Document it

After each component, update all four and say which ones you updated:

1. `Docs/guide/components.json`: summary, best practices, code.
2. `Docs/guide/meta.json`: status, app usage, parity, specs, what VoiceOver says, related, change log.
3. `Docs/FOLLOWUPS.md`: anything deferred (F-number).
4. Then `python3 scripts/audit-export.py && python3 scripts/build-docs.py`, plus a Linear comment on the ticket.

New decisions get an ID (letter + number) on the Decisions page. Removed or changed API goes in the release notes.
Don't remove an API the app still uses: deprecate it and add a follow-up.

## Pitfalls

- Off-screen snapshots can't draw UIKit controls (switch knob, glass), so use real simulator captures (`REAL_ONLY`).
- Hindi or other locales on a simulator change text height: use the English-only snapshot simulator.
- `text.document` and other newer SF Symbols are blank on iOS 17. Check availability.
- `/tmp` is wiped on reboot. Caches live in `~/Library/Caches/zsw-*`.
