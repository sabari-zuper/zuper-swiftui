---
name: zuper-native-design
description: Build, review or change iOS UI with the Zuper design system's native variant (`.zuperVariant(.native)`), so screens match Apple's iOS 26 / 27 controls pixel for pixel. Use whenever you write or review a SwiftUI screen that uses Zuper components, add or change a Zuper component, compare a component with Apple's control, pick a colour, font, spacing or radius for an iOS screen, or decide between a Zuper component and a SwiftUI control. Also use for "make it native", "match Apple", "HIG", "custom fields V2" and design-system review tasks.
---

# Zuper native design

The values (colours, text styles, spacing, radii, component tokens) live in `DESIGN.md` at the zuper-swiftui repo
root. Read it first. This skill is the workflow and the decisions behind the values.

**Two looks.** Every component has a **Default** look (`.zuper`, what the Zuper app ships, unchanged from 3.0.13
except the decided colour changes) and a **Native** look (`.zuperVariant(.native)` once on a screen, Apple's iOS
26 / 27 look). Use Default unless the ticket asks for native; a change to a component must keep the Default images
identical (snapshot gallery) unless the release notes list it. The rest of this skill is about Native; Default-only
rules are marked.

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

Colour (the tokens are iOS's colours since 4.0.0, decisions C3 / C4; Cloud and status Light tints keep 3.0.13 values, C5):

- **Brand (Product Normal)** = buttons only (B1). No `.accent` style. Product is the only family that stays Zuper's.
- **System blue** = tappable text and selection: links, phone and email values, action rows, checkmarks, Checkbox
  and Radio, the cursor (C2, N5, N6). Non-tappable text is never blue. Zuper Checkbox, Radio and the focus ring are already
  blue; where a parent view sets `.tint(...)`, set blue on the control (`.tint(Color(.systemBlue))`).
- **System green** = Switch, both variants (S1).
- Text contrast ≥ 4.5:1 in light and dark (A1).
- **Status** (`blue` / `green` / `orange` / `red` / `indico`): `…Normal` = system colour for fills and icons; `…Dark` =
  readable text shade (use it for text); `…Light` = the 3.0.13 tint in light mode (yellow warning, light pink error; 4.0 tint in dark mode and when pressed; C5), used for
  default-look boxes and badge backgrounds only. White text on a status fill goes on
  `Status.nativeSolidFillColor` (deeper), never on `…Normal`.
- **Neutrals:** `.inkDark` = label; `.inkNormal` / `.inkLight` / `.iconSecondary` = secondary label at 75 % (Apple's 60 %
  is 3.4:1 on white); `.cloud…` = the 3.0.13 light greys (C5) for default-look 1 pt lines, borders and grey fills;
  `.whiteNormal` = card colour; `.screen` = grouped background.
- **Native screens** never use `.cloud…` or `…Light`: lines are `separator` hairlines, fills the system fills, messages a
  neutral box with a coloured icon (N8). Don't use `opaqueSeparator` / system greys for 1 pt lines in the default look:
  198 on iOS 26 / 17, three times heavier than Apple's hairline (audit IOS-5119).

Layout:

- Group rows in `Card(header:footer:)` (N2). Messages and errors go in the footer. Never write a `Text` above or
  below a card as its title.
- Separate rows with `Separator().padding(NativeMetrics.rowSeparatorInsets)`, never `Divider()`.
- Row heights, insets, margins, radii: `NativeMetrics` only.
- Icon tiles (`ListChoice(icon: .sfSymbol(...), iconBackgroundColor:)`): pass a plain SF Symbol; native fits the white
  symbol inside 66 % of the tile like Apple's Settings (4.0.6, F41). Don't resize or pad the symbol yourself.
- Content buttons are bordered, never glass (N4). Glass is for bars and floating controls only.

Components with a decided native look (keep them that way):

- **DropDown (N7):** Apple's chevrons only: ⌃⌄ for a menu, `chevron.right` with a grey value for a navigation row, none
  for `.none`; custom suffix images become the menu chevron.
- **Alert (N10, N13):** compact inline message on a white card (title3 status icon, headline title, secondary message).
  One action as text (readable red for critical, blue otherwise); two as small capsules in the status colour, primary
  last. `cardColor: .grey` only for a message that should sit back on a white screen.
- **Destructive next to the main button (N12):** a red `ButtonLink(..., colorStyle: .destructive)` under it, never a second
  filled button. Filled status / destructive buttons use the deeper fill (white text ≥ 4.5:1, A1).
- **Menu with a button look:** `.menuStyle(.button).buttonStyle(Zuper.Button.ButtonStyle(style: .primary))`, label text and
  padding from `Button.Size` / `Button.Style`; never copy the style into app code (IOS-5197).
- **Custom rows and links (IOS-4880):** a row that owns its spacing takes `ListChoice(headerInsets: .none)`, pick-several
  people rows `.checkbox(isChecked:)`; a link beside a medium value `ButtonLink(weight: .medium)`. Never negative padding,
  a hand-drawn selection mark or a copied `ButtonLink` in app code.
- **Toast (N9):** Liquid Glass HUD capsule at the bottom above the tab bar, subheadline regular, announced to VoiceOver.
- **Dialog:** the system alert: 48 pt grey capsule buttons that darken when pressed.
- **EmptyState (N11):** compact: image up to 88 pt, headline title, secondary subheadline message, one regular-size
  brand button. Not for hints (a search start prompt is a secondary `Text`).
- **Skeleton:** static, `secondarySystemFill` (lighter than `.redacted`, which is too dark on large blocks).
- Full list of decisions (N1–N11, A1, B1, C2–C5, S1, P1, D1–D9) with reasons: guide › Decisions (`Docs/site/decisions.html`).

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
7. Run the checks that guard the decisions:
   - `scripts/gallery.sh`: snapshot gallery, both variants, iOS 27 / 26 / 17 (`.zuper` must not change unless decided).
   - `BadgeContrastTests`: every text colour ≥ 4.5:1 on its background, light and dark.
   - `VoiceOverDumpTests`: what VoiceOver announces, next to Apple's controls.
   - `ColorDumpTests` + `scripts/color-compare.py`: the Colour comparison page (3.0.13 / 4.0.0 / native per token).
   - Interactions and VoiceOver speech on a real iPhone: `Docs/DEVICE-CHECKLIST.md` (`scripts/device-page.sh <Page>`).
   Simulated taps are instant, so press states and animations can only be judged on a device.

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
- `scripts/gallery.sh` prints only the last 40 failure lines per simulator; run `xcodebuild test` directly to see them all.
- Colour changes reach the app directly (the tokens are public); scan its hard-coded colours before changing a family.
