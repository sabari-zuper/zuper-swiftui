---
version: alpha
name: Zuper Design System — iOS native variant
description: >-
  Zuper's SwiftUI components rendered with Apple's own controls, text styles, colours and measured metrics
  (`.zuperVariant(.native)`), so Zuper screens look like iOS 26 / 27 itself, with the Zuper brand on buttons only.
  Units: 1px in this file = 1 pt on iOS. Values that change by iOS version are grouped ios27 / ios26 / ios17.
  Source of truth for the numbers: Sources/Zuper/Foundation/Variant/ZuperVariant.swift (NativeMetrics).
---

# Zuper Design System — iOS native variant

## Overview

Zuper is a field-service app: technicians read and fill in jobs, quotes and custom fields on a phone, often outdoors
and in a hurry. The native variant should feel like **Apple's own apps (Settings, Contacts, Reminders)**: calm,
dense but readable, nothing decorative, every control behaving as iOS users expect.

Three ideas decide everything:

1. **Native first.** Where Apple has a control, the native variant draws it (`Toggle`, `Picker`, `DisclosureGroup`,
   `LabeledContent`, `ProgressView`, bordered buttons, the system alert). Where Apple has
   none (badges, toasts, timelines), the layout stays and every font, colour and metric comes from the system.
2. **Zuper is the single entry point.** Screens use `Zuper.*` components, never raw SwiftUI controls, so one change
   reaches every screen. The native look is a variant of a component, not a fork. Presentation and structure APIs
   are used directly and never wrapped: `.sheet`, `.alert`, `.confirmationDialog`, `.contextMenu`, `.searchable`,
   `List`, `Form`, `NavigationLink`, segmented `Picker`.
3. **Measured, not guessed.** Where SwiftUI has no API (row height, insets, section radius, alert size), values are
   measured from Apple's controls on the simulator, per iOS version, and kept in `NativeMetrics`. The parity target
   is **iOS 26 / 27 pixel for pixel** (decision P1). iOS 17 / 18 use their own system metrics; small differences
   there are accepted.

The variant is opt-in: `SomeScreen().zuperVariant(.native)`. The `.zuper` default is unchanged from 3.0.13 except
for documented decisions (the release notes list them).

## Where everything is

This file holds the tokens, roles and rules. The full guide is HTML in this repo; open the page that matches the task:

| Topic | Page |
|---|---|
| Start here: principles and every component | `@Docs/site/index.html` |
| Getting started, variants (`.zuperVariant(.native)`) | `@Docs/site/getting-started.html`, `@Docs/site/variants.html` |
| Typography: every text style, rules, text in components | `@Docs/site/typography.html` |
| Color: accent roles, semantic colours, status colours | `@Docs/site/color.html` |
| Colour comparison: every token 3.0.13 / 4.0.0 / native | `@Docs/site/color-comparison.html` |
| Layout and metrics (`NativeMetrics` per iOS version) | `@Docs/site/layout.html` |
| Liquid Glass: where glass is and isn't used | `@Docs/site/liquid-glass.html` |
| Accessibility | `@Docs/site/accessibility.html` |
| Decisions with reasons (N1–N11, A1, B1, C2–C5, S1, P1, D1–D9) | `@Docs/site/decisions.html` |
| Testing and verification status | `@Docs/site/testing.html` |
| Adding or changing a component | `@Docs/site/contributing.html` |
| Release notes (removed, deprecated, changed look) | `@Docs/site/release-notes.html` |
| Follow-ups and app migrations | `@Docs/FOLLOWUPS.md` |
| Device checklist (interactions, VoiceOver, key screens) | `@Docs/DEVICE-CHECKLIST.md` |

## Colors

Colour carries meaning, never decoration. There are exactly three accent roles:

- **Brand (Product Normal, black / white in dark mode):** filled and bordered **buttons** only. Labels on a brand
  fill use the opposite colour (white on black, black on white). Decision B1.
- **System Blue:** anything **tappable that is text** and anything **selected**: links, phone and email values,
  action-row titles, checkmarks, Checkbox and Radio, the text cursor. Decisions C2, N5, N6.
- **System Green:** the **Switch** when on, in both variants. Decision S1.

Everything else is semantic: `label` / `secondaryLabel` / `tertiaryLabel` for text, `separator` for lines, the
grouped backgrounds for screens and cards, `systemRed` for errors and destructive actions. Status colours (badges,
timeline) are shaded so text reaches **WCAG AA 4.5:1** in light and dark (decision A1, `BadgeContrastTests`). The Zuper
status tokens are the system colours (decision C3): `.blueNormal` = system blue, `.blueDark` = its readable text shade;
white text on a status fill sits on the deeper fill. The neutrals are iOS's too (decision C4): `.inkDark` = label,
`.inkNormal` / `.inkLight` = the secondary label colour at 75 %, `.whiteNormal` = the card colour, `.screen` = the grouped
background. Product stays the brand.

**Default look exception (4.0.4, decision C5):** two token families keep their **3.0.13 values**, because the system
colours made the default look heavier on real screens (audit IOS-5119):
- **Cloud** (`.cloudLight` / `.cloudNormal` / `.cloudDark` and states): 1 pt lines, borders and grey fills. Apple's
  `opaqueSeparator` is 198 on iOS 26 and 17, which at Zuper's 1 pt is three times heavier than Apple's hairline.
- **Status Light tints** (`.blueLight`, `.greenLight`, `.orangeLight`, `.redLight`, `.indicoLight` and states): boxes and
  badge backgrounds. The 15 % system tint turned yellow warnings orange and made red boxes heavier.
The tints are 3.0.13 in **light mode** (the base and the Hover step, used for borders and outlines); in dark mode and when
pressed they stay the 4.0 system tints, because the 4.0 text shades only reach 4.5:1 on those (`BadgeContrastTests`). **Native screens do not
use these tokens:** they draw lines with `separator` (hairline), fills with the system fills, and messages as neutral boxes
with a coloured icon (TipKit style).

The hex values below are reference values for tools; in code always use the semantic colour
(`Color(.label)`, `.tint`, `Color(.systemBlue)`), which adapts to dark mode, contrast settings and future iOS.

```yaml
colors:
  primary: "#000000"            # brand: Product Normal (buttons)
  on-primary: "#FFFFFF"
  tappable: "#0088FF"           # systemBlue (iOS 27): tappable text, selection, cursor
  switch-on: "#34C759"          # systemGreen
  error: "#FF383C"              # systemRed (iOS 27): errors, required asterisk, destructive
  # Status families (decision C3): Normal = system colour (fills, icons); Dark = readable text shade (>= 4.5:1, A1);
  # Light = 15 % tint (see components). Values are iOS 27 light mode.
  status:
    info: "#0088FF"
    info-text: "#0061B5"
    success: "#34C759"
    success-text: "#1E7133"
    warning: "#FF8D28"
    warning-text: "#945217"
    critical: "#FF383C"
    critical-text: "#B5282B"
  # Default (.zuper) look only, 3.0.13 values (decision C5, 4.0.4). Native uses separator / system fills instead.
  zuper-default:
    cloud-light: "#F5F5F5"
    cloud-normal: "#EEEEEE"     # 1 pt lines, borders, grey button fill
    cloud-dark: "#DFDFDF"
    tint-info: "#E1F5FE"
    tint-success: "#D7F0E5"
    tint-warning: "#FEF2D5"     # yellow warning box
    tint-critical: "#FFEBEE"    # light pink error box
  light:
    background: "#F2F2F7"       # systemGroupedBackground
    surface: "#FFFFFF"          # secondarySystemGroupedBackground (cards, rows)
    on-surface: "#000000"       # label
    on-surface-secondary: "rgba(60, 60, 67, 0.75)"  # secondaryLabel at 75 % (C4: 4.5:1 for small text)
    on-surface-tertiary: "rgba(60, 60, 67, 0.3)"    # tertiaryLabel, placeholders, chevrons
    separator: "rgba(60, 60, 67, 0.29)"
  dark:
    primary: "#FFFFFF"
    on-primary: "#000000"
    tappable: "#0091FF"
    switch-on: "#30D158"
    error: "#FF4245"
    status-info: "#0091FF"
    status-info-text: "#0F98FF"
    status-success: "#30D158"
    status-success-text: "#34D25B"
    status-warning: "#FF9230"
    status-warning-text: "#FF9434"
    status-critical: "#FF4245"
    status-critical-text: "#FF5558"
    background: "#000000"
    surface: "#1C1C1E"
    on-surface: "#FFFFFF"
    on-surface-secondary: "rgba(235, 235, 245, 0.75)"
    on-surface-tertiary: "rgba(235, 235, 245, 0.3)"
    separator: "rgba(84, 84, 88, 0.6)"
```

## Typography

One family: **SF Pro**, through Apple's text styles only, so Dynamic Type works everywhere. Sizes below are at the
default text size (Large); every style grows with the user's setting up to the accessibility sizes. Never set a
point size.

- **Body** is the row text (titles, values, field input).
- **Subheadline** is Zuper's default `Text` size and the secondary line of a row (descriptions, field labels above a
  value).
- **Headline** is the section header on iOS 26 / 27 (sentence case, as written). On iOS 17 headers are uppercase
  footnote; the native Card does that itself.
- **Footnote** is the section footer and form messages.
- Titles (Large Title … Title 3) are for screen and section titles, with the `.isHeader` trait.

```yaml
typography:
  large-title: {fontFamily: SF Pro, fontSize: 34px, fontWeight: 400, lineHeight: 41px}
  title-1:     {fontFamily: SF Pro, fontSize: 28px, fontWeight: 400, lineHeight: 34px}
  title-2:     {fontFamily: SF Pro, fontSize: 22px, fontWeight: 400, lineHeight: 28px}
  title-3:     {fontFamily: SF Pro, fontSize: 20px, fontWeight: 400, lineHeight: 25px}
  headline:    {fontFamily: SF Pro, fontSize: 17px, fontWeight: 600, lineHeight: 22px}
  body:        {fontFamily: SF Pro, fontSize: 17px, fontWeight: 400, lineHeight: 22px}
  callout:     {fontFamily: SF Pro, fontSize: 16px, fontWeight: 400, lineHeight: 21px}
  subheadline: {fontFamily: SF Pro, fontSize: 15px, fontWeight: 400, lineHeight: 20px}
  footnote:    {fontFamily: SF Pro, fontSize: 13px, fontWeight: 400, lineHeight: 18px}
  caption-1:   {fontFamily: SF Pro, fontSize: 12px, fontWeight: 400, lineHeight: 16px}
  caption-2:   {fontFamily: SF Pro, fontSize: 11px, fontWeight: 400, lineHeight: 13px}
```

## Layout

Screens are **inset-grouped**: a grouped background with rounded cards (`Card`, Apple's section), each holding rows.
Rows have a minimum height and grow with their content; their side inset lines up text, separators and headers.
Margins grow with Dynamic Type at about a third of the text rate, as Apple's do (`rowVerticalPadding(scaled:)`).

```yaml
spacing:
  section-gap: 35px             # between two cards (all versions)
  row-vertical-margin: 11px     # around content taller than the row minimum
  disclosure-indent: 20px       # rows inside an expanded Collapse
  ios27:
    section-margin: 16px        # card to screen edge
    row-inset: 20px             # text inset inside a card
    row-min-height: 52px
    header-overlap: 7.6px       # header sits inside the section gap
    footer-overlap: 11.4px
    content-inset-vertical: 15px
  ios26:
    section-margin: 16px
    row-inset: 16px
    row-min-height: 56px
    header-overlap: 7.6px
    footer-overlap: 11.4px
    content-inset-vertical: 15px
  ios17:
    section-margin: 20px
    row-inset: 20px
    row-min-height: 44px
    header-overlap: 0.3px
    footer-overlap: 5.4px
    content-inset-vertical: 13px
```

## Elevation & Depth

Depth comes from **tonal layers**, not shadows: cards (`surface`) sit on the grouped `background`. Separators are
1 pt on iOS 26 / 27 (a pixel on 17), in `separator`, inset to the row text, and take no layout height (they are
drawn into the bottom of the row above, as Apple's are).

**Liquid Glass** is for the navigation and control layer only (bars, toolbars, floating buttons, sheets), where the
system applies it. Content (cards, rows, content buttons) never gets glass (decision N4).

## Shapes

```yaml
rounded:
  full: 9999px                  # buttons, badges, switches (capsules)
  ios27:
    section: 24px
    alert: 38px
  ios26:
    section: 24px
    alert: 35px
  ios17:
    section: 10px
    alert: 14px
```

## Motion

Native controls animate with the system's own motion (switch, disclosure, menus, sheets); Zuper adds no custom
durations or curves. Animate only state changes the user caused, with `withAnimation` defaults, and respect Reduce
Motion (the system controls already do).

## Voice & Content Strategy

- **Tone:** plain, short and calm. Say what happened and what to do next.
- **Capitalization:** sentence case everywhere (headers, buttons, labels, menu items). Never uppercase text yourself;
  the native Card does it only where iOS does (iOS 17 headers).
- **Buttons:** a verb naming the outcome ("Save job", "Add note"), not "OK" or "Submit".
- **Status:** say it in words, never by colour alone (a red badge also says "Overdue").
- **Empty states:** what belongs here, and one action to add it.
- **Errors:** below the card as its footer, in red, saying what is wrong ("Enter a valid email address.").

## Components

The guide (`@Docs/site/index.html`) has one page per component: best practices, specifications, what VoiceOver
says, comparison with Apple, change log. Each component maps to one Apple control:

| Zuper | Native variant draws | Rule |
|---|---|---|
| Card | List section (inset grouped) | `Card(header:footer:)`; rows straight inside |
| ListChoice | List row | Selection = plain blue checkmark; action rows blue title; icon tiles = white symbol fitted to 66 % of the tile, as Settings |
| KeyValue | Contacts field / `LabeledContent` | Tappable values blue |
| InputField | `LabeledContent { TextField }` form row | Message = card footer; required = red asterisk |
| DropDown | menu `Picker` row | Apple's chevrons only (N7): ⌃⌄ for a menu, `chevron.right` + grey value for navigation, none for `.none` |
| Collapse | `DisclosureGroup` | Children indented 20 pt |
| Button | `.borderedProminent` / `.bordered` | Brand colour; capsule; no glass; destructive and status fills in the deeper status fill (4.5:1) |
| ButtonLink | `.borderless` button | Blue; destructive in the readable red (N12) |
| Switch | `Toggle` | Green, both variants |
| Checkbox / Radio | List edit-mode selection circle | Blue, 21 pt |
| Text | `Text` with a text style | Always pass `size:` |
| Icon | SF Symbol in the text style | Baseline-aligned with text |
| Separator | List row separator | 1 pt, no layout height |
| BadgeList | `Label` as a List row | Fixed icon column |
| Badge | Status label (no Apple control) | Say the status in words; text ≥ 4.5:1 on its tint (A1) |
| Progress | `ProgressView(value:)` | Reads its percentage to VoiceOver |
| Timeline | System colours (no Apple control) | Each step tells VoiceOver its state |
| ZText | `Text` with a coloured part | Only for a coloured part (required asterisk, highlight); otherwise `Text` |
| Heading *(deprecated)* | — | Use `Text(_:size:weight:)` + `.accessibilityAddTraits(.isHeader)` |
| Illustration *(deprecated)* | — | Use `Image(name, bundle:).resizable().scaledToFit()` |
| NotificationBadge *(deprecated)* | — | Use `Badge`; `.badge(n)` in Lists and tab bars |
| Dialog | System alert layout | 320 pt wide; 48 pt grey capsule buttons that darken when pressed |
| Alert | Compact inline message (N10, N13); iOS has no inline alert | Card colour (`cardColor: .white`, or `.grey`), title3 status icon, headline title, secondary message; one action as text (readable red for critical, blue otherwise); two actions as small capsules, primary last |
| Toast | Liquid Glass HUD capsule (N9) | At the bottom above the tab bar, hugs the message, subheadline regular; announced to VoiceOver |
| Skeleton | `secondarySystemFill` | Static, lighter than `.redacted` so large blocks stay light; shapes as the screen sets them |
| EmptyState | Compact empty state (N11); Apple's `ContentUnavailableView` was too loud inside tabs and lists | Image up to 88 pt, headline title, subheadline secondary message, one regular-size brand button |

### Component pages

Every component has a guide page with when to use it, best practices, specifications, what VoiceOver says, the comparison with
Apple's control and its change log. Read the page before using or changing a component.

- **Foundations:** Text `@Docs/site/components/Text.html`, Heading `@Docs/site/components/Heading.html`, ZText `@Docs/site/components/ZText.html`, Icon `@Docs/site/components/Icon.html`, Separator `@Docs/site/components/Separator.html`, Illustration `@Docs/site/components/Illustration.html`
- **Layout:** Card `@Docs/site/components/Card.html`, KeyValue `@Docs/site/components/KeyValue.html`, Collapse `@Docs/site/components/Collapse.html`, ListChoice `@Docs/site/components/ListChoice.html`, Timeline `@Docs/site/components/Timeline.html`
- **Controls:** Button `@Docs/site/components/Button.html`, ButtonLink `@Docs/site/components/ButtonLink.html`, Switch `@Docs/site/components/Switch.html`, Checkbox `@Docs/site/components/Checkbox.html`, Radio `@Docs/site/components/Radio.html`, InputField `@Docs/site/components/InputField.html`, DropDown `@Docs/site/components/DropDown.html`, Progress `@Docs/site/components/Progress.html`
- **Feedback:** Alert `@Docs/site/components/Alert.html`, Dialog `@Docs/site/components/Dialog.html`, Toast `@Docs/site/components/Toast.html`, EmptyState `@Docs/site/components/EmptyState.html`, Skeleton `@Docs/site/components/Skeleton.html`
- **Status:** Badge `@Docs/site/components/Badge.html`, NotificationBadge `@Docs/site/components/NotificationBadge.html`, BadgeList `@Docs/site/components/BadgeList.html`

```yaml
components:
  button-primary:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.on-primary}"
    typography: "{typography.body}"
    rounded: "{rounded.full}"
  button-secondary:
    backgroundColor: "rgba(120, 120, 128, 0.16)"
    textColor: "{colors.light.on-surface}"
    rounded: "{rounded.full}"
  button-link:
    textColor: "{colors.tappable}"
  switch-on:
    backgroundColor: "{colors.switch-on}"
  selection-control:
    textColor: "{colors.tappable}"
    size: 21px
  card:
    backgroundColor: "{colors.light.surface}"
    rounded: "{rounded.ios27.section}"
  card-header:
    typography: "{typography.headline}"
    textColor: "{colors.light.on-surface-secondary}"
  card-footer:
    typography: "{typography.footnote}"
    textColor: "{colors.light.on-surface-secondary}"
  list-row:
    height: "{spacing.ios27.row-min-height}"
    padding: "{spacing.ios27.row-inset}"
    typography: "{typography.body}"
  list-row-description:
    typography: "{typography.subheadline}"
    textColor: "{colors.light.on-surface-secondary}"
  form-message-error:
    typography: "{typography.footnote}"
    textColor: "{colors.error}"
  screen:
    backgroundColor: "{colors.light.background}"
  row-chevron:
    textColor: "{colors.light.on-surface-tertiary}"
  separator:
    backgroundColor: "{colors.light.separator}"
    height: 1px
  # Dark mode
  screen-dark:
    backgroundColor: "{colors.dark.background}"
  card-dark:
    backgroundColor: "{colors.dark.surface}"
    textColor: "{colors.dark.on-surface}"
  card-header-dark:
    textColor: "{colors.dark.on-surface-secondary}"
  row-chevron-dark:
    textColor: "{colors.dark.on-surface-tertiary}"
  separator-dark:
    backgroundColor: "{colors.dark.separator}"
  button-primary-dark:
    backgroundColor: "{colors.dark.primary}"
    textColor: "{colors.dark.on-primary}"
  button-link-dark:
    textColor: "{colors.dark.tappable}"
  switch-on-dark:
    backgroundColor: "{colors.dark.switch-on}"
  form-message-error-dark:
    textColor: "{colors.dark.error}"
  # Default (.zuper) look, 3.0.13 values (C5).
  separator-default:
    backgroundColor: "{colors.zuper-default.cloud-normal}"
  button-neutral-default:
    backgroundColor: "{colors.zuper-default.cloud-normal}"
  skeleton-default:
    backgroundColor: "{colors.zuper-default.cloud-light}"
  control-disabled-default:
    backgroundColor: "{colors.zuper-default.cloud-dark}"
  alert-info-default:
    backgroundColor: "{colors.zuper-default.tint-info}"
  alert-success-default:
    backgroundColor: "{colors.zuper-default.tint-success}"
  alert-warning-default:
    backgroundColor: "{colors.zuper-default.tint-warning}"
  alert-critical-default:
    backgroundColor: "{colors.zuper-default.tint-critical}"
  # Status (C3): text in the readable shade; icons and fills in the system colour. Box / badge tints: 3.0.13 in the
  # default look (C5), neutral box + coloured icon in native.
  badge-info:
    textColor: "{colors.status.info-text}"
  status-icon-info:
    textColor: "{colors.status.info}"
  badge-info-dark:
    textColor: "{colors.dark.status-info-text}"
  status-icon-info-dark:
    textColor: "{colors.dark.status-info}"
  badge-success:
    textColor: "{colors.status.success-text}"
  status-icon-success:
    textColor: "{colors.status.success}"
  badge-success-dark:
    textColor: "{colors.dark.status-success-text}"
  status-icon-success-dark:
    textColor: "{colors.dark.status-success}"
  badge-warning:
    textColor: "{colors.status.warning-text}"
  status-icon-warning:
    textColor: "{colors.status.warning}"
  badge-warning-dark:
    textColor: "{colors.dark.status-warning-text}"
  status-icon-warning-dark:
    textColor: "{colors.dark.status-warning}"
  badge-critical:
    textColor: "{colors.status.critical-text}"
  status-icon-critical:
    textColor: "{colors.status.critical}"
  badge-critical-dark:
    textColor: "{colors.dark.status-critical-text}"
  status-icon-critical-dark:
    textColor: "{colors.dark.status-critical}"
```

## Do's and Don'ts

Each rule can be checked in code review or with grep.

- Do use a `Zuper.*` component; don't use a raw SwiftUI control on a screen when a Zuper one exists.
- Do pass `size:` to every `Text`; don't use `.font(.system(size:))` or a custom font in native screens.
- Do use semantic colours (`label`, `secondaryLabel`, `separator`, `.tint`); don't use hex or RGB colours in a view.
- Do draw default-look lines and grey fills with the Cloud tokens (3.0.13 values, C5); don't use `opaqueSeparator` or
  system greys for 1 pt lines in the default look: they are much darker on iOS 26 and 17.
- Do colour tappable text and selection system blue; don't make non-tappable text blue.
- Do use the brand colour for buttons only; don't add an `.accent` / blue button style.
- Do use Apple's green `Toggle` (Zuper `Switch`); don't draw a custom switch.
- Do group rows with `Card(header:footer:)`; don't write your own `Text` above or below a card as its title or note.
- Do put a field's message in the card footer; don't put error text inside the row.
- Do separate rows with `Separator().padding(NativeMetrics.rowSeparatorInsets)`; don't use `Divider()`.
- Do take row heights, insets and radii from `NativeMetrics`; don't hard-code 44, 16 or 10 in a native screen.
- Do keep content buttons bordered; don't apply `.glassEffect` to cards, rows or content buttons.
- Do use the segmented `Picker` for 2-3 options; don't rebuild tabs or radio groups.
- Do give icon-only controls an `accessibilityLabel`; don't convey status by colour alone.
- Do keep text at 4.5:1 contrast or more in light and dark; don't put status text on a fill that fails it.
- Do use `.sheet`, `.alert`, `.confirmationDialog`, `.contextMenu`, `.searchable`, `List`, `Form` directly; don't wrap
  them in Zuper components.
- Do use SF Symbols available on iOS 17 (`doc.text`, not `text.document`, which is iOS 18+).
- Do draw body text in a status colour with the `…Dark` token (`.redDark`); don't use `…Normal` for small text (it is the bright fill colour).
- Do put white text on a status fill only over `Status.nativeSolidFillColor`; don't put white text on `…Normal` (green and orange fail 4.5:1).
- Do use `.inkNormal` (secondary label at 75 %) for secondary text; don't use `.tertiaryLabel` for text people must read.
- Do let DropDown draw its chevron (pass `.chevronDown`, `.chevronRight` or `.none`); don't pass a custom arrow image.
- Do show inline messages with `Alert` (status icon + text); don't tint the whole message box.
- Do confirm actions with `toastQueue.add(...)`; don't put actions or long errors in a toast.
- Do give inline messages one action where you can (drawn as text, N10); two actions are small capsules (N13). Don't use a two-button Alert for a routine error.
- Do give a `Menu` the button look with `.menuStyle(.button).buttonStyle(Zuper.Button.ButtonStyle(style: .primary))`; don't copy
  the button style into app code (IOS-5197).
- Do give a custom row that owns its spacing `ListChoice(headerInsets: .none)` and pick-several rows `.circleCheck(isChecked:)`;
  don't cancel the row insets with negative padding or draw the selection circle in app code (IOS-4880).
- Do set `ButtonLink(weight: .medium)` for a link beside a medium value; don't copy `ButtonLink` to change its weight (IOS-4880).
- Do put a destructive action next to the main button as a red text link under it (`ButtonLink(..., colorStyle: .destructive)`, N12); don't stack two filled buttons.
- Don't use `EmptyState` for hints such as a search start prompt; use a secondary `Text`.
