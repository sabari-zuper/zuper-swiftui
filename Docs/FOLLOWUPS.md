# Native variant follow-ups (IOS-4997)

Running list from the component-by-component review. Each item becomes its own Linear ticket once the review
of all 33 components is done and the list is approved. Do not create the tickets before approval.

| # | Area | Task | Depends on | From |
|---|---|---|---|---|
| F1 | App | Migrate the 17 `Heading(...)` calls to `Text(_:size:weight:)` + `.accessibilityAddTraits(.isHeader)`; Title 2 uses `.bold` (Apple's emphasized weight). | 4.0.0 bump | Review 2/33 (D1) |
| F2 | App | Migrate the 31 ZText calls (30 copy, 1 plain) to `Text` (+ `.textSelection(.enabled)` for copy). | 4.0.0 bump | Review 3/33 (D2) |
| F3 | Design system | Remove the deprecated `Heading` init after F1 ships, the `Illustration` init after F18, and `NotificationBadge` after F29. | F1, F18, F29 | D1, D4, D7 |
| F4 | Design system | Remove the deprecated `ZText(isSelectable:)` overload and `SelectableLabelWrapper` after F2 ships. | F2 | D2 |
| F5 | Design + design system | Decide how a required field looks in native (Apple forms rarely mark them) and whether Zuper `Text` accepts an `AttributedString`; then move the 14 formatted ZText calls (11 required asterisk, 3 highlight) and deprecate ZText. | — | Review 3/33 |
| F6 | QA | Confirm long-press Copy with `.textSelection(.enabled)` on a real iOS 17 device (simulator clipboard stayed empty for Apple's own Text too). | — | Review 3/33 |
| F7 | Tooling | Optional lint: flag `.font(...)` / `.foregroundColor(...)` on Zuper `Text` / `Heading` (ignored by the component). | — | Review 1/33 |
| F8 | QA | Toast evidence on a real simulator (glass), iPad layouts, interactions (taps, focus, VoiceOver) for the native variant. | — | Audit gaps |
| F9 | Design system | Re-measure `NativeMetrics` (`scripts/audit-capture.sh`) on every new iOS release. | each iOS | Audit (M1) |
| F10 | Design system | Verify the ListChoice / Tile press highlight (`systemGray4`) against a system List row. | — | M2 |
| F11 | Design system | KeyValue `keySize` unused in `.zuper` (K1); `Color.separator` is opaque Cloud Normal, not `.separator` (C1). | — | K1, C1 |
| F12 | CI | Run the snapshot gallery (`scripts/gallery.sh`) in CI on iOS 27 / 26 / 17. | — | Testing |
| F13 | Docs | Remove or update the outdated pre-4.0.0 docs (SAFE_MIGRATION_STRATEGY.md and others). | — | Docs |
| F14 | App | Native custom fields V2 (view-only) on every detail screen, flag `ios_custom_fields_v2`, one gate in `CustomFieldView`: flag on → `Card` + `Collapse` + vertical `KeyValue` rows in `.zuperVariant(.native)`; flag off → `CustomFieldCollapseView` unchanged. Decisions N5: Edit = long-press menu on the header + visible Edit button in the card (no header pencil); Apple's 20 pt indent; only tappable values blue. Rewrite ExecPlan EXEC-037 first (the draft was not committed and is lost). | 4.0.0 | Goal 2, review 10/33 |
| F15 | Design system | `.zuper` Icon images do not grow with Dynamic Type (only the frame height scales, leaving empty space; 462 image calls). Fixed in `.native`; fixing `.zuper` changes existing screens at large text sizes. | Design decision | Review 5/33 |
| F16 | App | Screens moving to `.native` should use `Separator()` instead of SwiftUI `Divider()` (166 calls in the app): on iOS 26+ `Divider()` is darker and thinner than the List separator. Migrate per screen when it goes native; optional lint. | Per screen | Review 6/33 |
| F17 | Design system | Make `.native` the default variant (`@Entry var zuperVariant = .native`, a major version, e.g. 5.0.0) once most screens are native; screens still needing the old look set `.zuperVariant(.zuper)`. Then remove the `.zuper` code paths and the variant. | Most screens native | Review 6/33 |
| F18 | App | Migrate the 4 direct `Illustration(...)` calls (AddProposalOptionView, CustomDocumentImportView, ForgotPassword, ResetPassword) to SwiftUI `Image`. | 4.0.0 bump | Review 7/33 (D4) |
| F19 | Design | Native empty states and alerts without artwork, as Apple: map the 20 EmptyState images (113 `emptyPlaceholder`, 29 `errorPlaceholder`, …) to SF Symbols per screen; decide on the success illustration in 7 Dialogs. | EmptyState / Dialog review | Review 7/33 |
| F20 | App | When a screen goes native, replace hand-built titles / notes around cards (a `Text` above or below a `Card`, often uppercase footnote) with `Card(header:footer:)`; custom fields V2 group titles use it from the start. Also set the first section's top spacing on native screens (measured: Apple's first card is 6 pt higher on iOS 26/27, 12 pt on 17 than the audit screen's). | Per screen | Review 8/33 |
| F21 | App | When a screen goes native, replace the app's own collapse views (CustomFieldCollapseView, PricelistCollapseView, PPMCollapseView, JobRecurrentCollapseView, ServiceTerritoryCollapseView, ProductOptionsCollapseView, AssetInspectionFormCollapseView, PaymentMethodsCollapseSection, …) with `Collapse`: they never follow `.zuperVariant`. Edit moves to a long-press menu + Edit button (N5). | Per screen | Review 10/33 |
| F22 | QA | **Before 4.0.0.** Compare tapping with Apple on the simulator: row press highlight (M2 `systemGray4`, unverified), Collapse open / close, switch and checkmark changes, animations. So far only still screenshots were compared. | End of review | Verification status |
| F23 | QA | **Before 4.0.0.** VoiceOver pass on a device for native screens: rows, "selected" checkmarks, "expanded / collapsed" Collapse, Card headers as headings, copyable text. | End of review | Verification status |
| F24 | QA | iPad: native layouts (Card margins, rows, Dialog width) on iPad, portrait and landscape. | After 4.0.0 | Verification status |
| F25 | Design system | iOS 17 rows (ListChoice, Collapse children) are about 2.5 pt taller than Apple's; iOS 26 / 27 match. | After 4.0.0 | Reviews 10–11/33 |
| F26 | QA | **Before tagging 4.0.0.** Compile the whole Zuper app against the final branch in an isolated checkout (not a worktree other sessions build in): 0 Swift errors expected, warnings 17 Heading / 30 isSelectable / 4 Illustration. Last full compile passed after D5 (Tile); D6 (HorizontalScroll) was verified by 0 references. | Before tag | Review 14/33 |
| F27 | Design system | The package has no translations: new spoken text (Timeline step states "Completed", "Current step", "Upcoming", …) is English only (`String(localized:bundle:)`, falls back to English). Add a String Catalog with the app's languages. | — | Review 15/33 |
| F28 | Design system | `.zuper` status badges are unreadable in dark mode (green / orange text on their background 1.0:1, info 1.4:1) and orange is 2.4:1 in light mode. Fixed in `.native` (A1); fixing `.zuper` changes existing screens, so it needs a design decision. | Design decision | Review 16/33 |
| F29 | App | Migrate the 2 `NotificationBadge` calls (ZuperMessageCardView, MailConversationCardView) to `Badge`; check the Messages list (Badge is 24 pt tall, NotificationBadge about 25 pt). | 4.0.0 bump | Review 17/33 (D7) |
| F30 | App | **Bug today:** the SF Symbol `text.document` is iOS 18+, so on iOS 17 it draws nothing: JobStatusHistoryCardView ("View checklist"), JobDetailsV2QuickAddMenuView, JobDocumentTemplatePickerSheet. Use `doc.text` (all versions). Also make the "View checklist" line a Button instead of `.onTapGesture` (VoiceOver). | — | Review 18/33 |
