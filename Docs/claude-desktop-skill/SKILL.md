---
name: zuper-native-design
description: Zuper iOS design system (zuper-swiftui 4.x) for designing, writing or reviewing Zuper iOS screens in SwiftUI, especially native screens that should look like iOS 26 / 27. Use when someone asks for a Zuper screen, mock-up, component choice, colours, fonts, spacing, "make it native", "match Apple", HIG, DESIGN.md, or a design review of Zuper iOS UI.
---

# Zuper native design

The full design system is in **`DESIGN.md`** in this skill folder (Google DESIGN.md format): tokens (colours light and
dark, text styles, spacing, corner radii), the colour roles, a component table and checkable do / don't rules. **Read it
before answering.** The illustrated guide (one page per component, with specifications, what VoiceOver says and a
comparison with Apple) is online: https://sabari-zuper.github.io/zuper-swiftui/

## Rules to apply every time

1. **Pick the component.** Presentation and structure stay SwiftUI (`.sheet`, `.alert`, `.confirmationDialog`,
   `.contextMenu`, `.searchable`, `List`, `Form`, segmented `Picker`). Everything else uses a Zuper component: `Card`,
   `ListChoice`, `KeyValue`, `InputField`, `DropDown`, `Collapse`, `Button`, `ButtonLink`, `Switch`, `Checkbox`, `Radio`,
   `Text`, `ZText`, `Icon`, `Separator`, `Badge`, `BadgeList`, `Timeline`, `Progress`, `Alert`, `Dialog`, `Toast`,
   `EmptyState`, `Skeleton`. Removed in 4.0: TextLink, Tile, TileGroup, HorizontalScroll, Tag, TagGroup, Tabs.
   Deprecated: Heading → `Text` + `.isHeader`; Illustration → `Image`; NotificationBadge → `Badge`.
2. **Native screens:** `.zuperVariant(.native)` once on the screen; rows grouped in `Card(header:footer:)`, separated by
   `Separator().padding(NativeMetrics.rowSeparatorInsets)`; metrics from `NativeMetrics`; field messages in the card footer.
3. **Colour roles:** brand (Product Normal, black / white in dark) = buttons only; system blue = tappable text and
   selection; green = Switch; status text uses the `…Dark` tokens, fills and icons `…Normal`; default-look boxes use the
   `…Light` tints and lines the `.cloud…` greys (3.0.13 values, C5), native uses `separator` and neutral boxes with a
   coloured icon; white text on a status fill only on the deeper fill; secondary text `.inkNormal` (75 % grey). No hex colours.
4. **Text:** Apple text styles only, always pass `size:` (default `.subheadline`), sentence case, headings get `.isHeader`.
5. **Decided looks:** DropDown draws Apple's chevrons only; Alert is a compact inline message (TipKit's TipView only with
   two buttons); Toast is a glass HUD capsule at the bottom, regular weight; Dialog is the system alert; EmptyState is a
   compact block (headline title, brand button); Skeleton is static.
6. **Check:** light and dark, the largest accessibility text size, text contrast ≥ 4.5:1, and the do / don't list in
   `DESIGN.md`. Explain any rule you bend.

When you write code, follow the example style: `Zuper.Button(saveText, style: .primary) { … }`,
`Text(title, size: .body)`, `Card(header: "Customer") { KeyValue("Phone", value: phone) }`.
