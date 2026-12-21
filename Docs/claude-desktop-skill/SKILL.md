---
name: zuper-ios-native-design
description: Zuper iOS design system (zuper-swiftui 4.x) for designing, writing or reviewing Zuper iOS screens in SwiftUI, especially native screens that should look like iOS 26 / 27. Use when someone asks for a Zuper screen, mock-up, component choice, colours, fonts, spacing, "make it native", "match Apple", HIG, DESIGN.md, or a design review of Zuper iOS UI.
---

# Zuper native design

Two files in this skill folder hold the design system. **Read them before answering:**

- **`DESIGN.md`** (Google DESIGN.md format): tokens (colours light and dark, text styles, spacing, corner radii), the
  colour roles, a component table and checkable do / don't rules.
- **`components.json`**: the exact rules for each of the 27 components: `use` (when to use it), `do`, `dont`, `code`
  (sample code), `native` (the native look), `apple` (the Apple control it matches), `a11y` (what VoiceOver says).
  For any component you pick, read its entry.

The illustrated guide (one page per component, with specifications and pictures) is online:
https://sabari-zuper.github.io/zuper-swiftui/

**Be precise:** for each choice, quote the line from `components.json` or `DESIGN.md` that supports it. If the files
don't answer something, say "not in the docs" and say what you chose instead of guessing. Report functional problems
(wrong action, missing state) even when no design rule covers them.

## Two looks: Default and Native

Every Zuper component has two looks. **Decide which one first, and say which one you used.**

| | **Default** (`.zuper`) | **Native** (`.zuperVariant(.native)`) |
|---|---|---|
| What it is | The Zuper look the app ships today (same as 3.0.13) | Apple's own iOS 26 / 27 look (Settings, Contacts style) |
| When | **Always, unless the request or ticket asks for native** | Only when asked ("native", "like iOS / Apple"), for a whole screen |
| How | Nothing to add | `.zuperVariant(.native)` once on the screen |
| Lines, grey fills | `.cloud…` greys (3.0.13 values, C5) | system `separator` hairlines, system fills |
| Status boxes, badges | `…Light` tints | neutral box with a coloured icon, system tints |
| Inline Alert | Zuper alert box | compact white card: icon, headline, message; 1 action as text, 2 as small capsules |
| EmptyState | Zuper illustration layout | compact block with a brand button (N11) |
| Toast | top | glass capsule at the bottom (N9) |
| Rows | Zuper rows | system list rows (taller), Settings-style icon tiles |

Both looks share: brand = buttons only, system blue = tappable text and selection (Checkbox, Radio, focus ring),
green Switch, Apple text styles, text contrast ≥ 4.5:1. If you are not sure which look is wanted, use **Default** and
offer the native version.

## Rules to apply every time

1. **Pick the component.** Presentation and structure stay SwiftUI (`.sheet`, `.alert`, `.confirmationDialog`,
   `.contextMenu`, `.searchable`, `List`, `Form`, segmented `Picker`). Everything else uses a Zuper component: `Card`,
   `ListChoice`, `KeyValue`, `InputField`, `DropDown`, `Collapse`, `Button`, `ButtonLink`, `Switch`, `Checkbox`, `Radio`,
   `Text`, `ZText`, `Icon`, `Separator`, `Badge`, `BadgeList`, `Timeline`, `Progress`, `Alert`, `Dialog`, `Toast`,
   `EmptyState`, `Skeleton`. Removed in 4.0: TextLink, Tile, TileGroup, HorizontalScroll, Tag, TagGroup, Tabs.
   Deprecated: Heading → `Text` + `.isHeader`; Illustration → `Image`; NotificationBadge → `Badge`.
2. **Native screens:** `.zuperVariant(.native)` once on the screen; rows grouped in `Card(header:footer:)`, separated by
   `Separator().padding(NativeMetrics.rowSeparatorInsets)`; metrics from `NativeMetrics`; field messages: pass `message:` to the field. Icon tiles
   (`ListChoice(icon: .sfSymbol(...), iconBackgroundColor:)`): pass a plain SF Symbol; native fits it inside 66 % of the
   tile like Apple's Settings.
3. **Colour roles:** brand (Product Normal, black / white in dark) = buttons only; system blue = tappable text and
   selection; green = Switch; status text uses the `…Dark` tokens, fills and icons `…Normal`; default-look boxes use the
   `…Light` tints and lines the `.cloud…` greys (3.0.13 values, C5), native uses `separator` and neutral boxes with a
   coloured icon; white text on a status fill only on the deeper fill; secondary text `.inkNormal` (75 % grey). No hex colours.
4. **Text:** Apple text styles only, always pass `size:` (default `.subheadline`), sentence case, headings get `.isHeader`.
5. **Decided looks:** DropDown draws Apple's chevrons only; Alert is a compact inline message on a white card (one action
   as text, two as small capsules; `cardColor: .grey` optional); a destructive action under the main button is a red
   `ButtonLink`, not a second filled button; filled status / destructive buttons use the deeper fill; a `Menu` that looks like a button uses
   `.menuStyle(.button).buttonStyle(Zuper.Button.ButtonStyle(style: .primary))`; pick-several rows with an avatar use `ListChoice(headerInsets: .none)` with `.circleCheck(isChecked:)`; a link beside a medium value is `ButtonLink(weight: .medium)`; Toast is a glass HUD capsule at the bottom, regular weight; Dialog is the system alert; EmptyState is a
   compact block (headline title, brand button); Skeleton is static.
6. **Check:** light and dark, the largest accessibility text size, text contrast ≥ 4.5:1, and the do / don't list in
   `DESIGN.md`. Explain any rule you bend.

When you write code, follow the example style: `Zuper.Button(saveText, style: .primary) { … }`,
`Text(title, size: .body)`, `Card(header: "Customer") { KeyValue("Phone", value: phone) }`.
