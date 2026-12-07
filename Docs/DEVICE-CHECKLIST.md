# Device checklist before 4.0.0 (F22 interactions, F23 VoiceOver, F40 key screens)

> **§1 and §2 done (7 Dec 2026):** Sabari tested every native component on a device; all passed. §3 (key app screens in
> light and dark, F40) runs with the app's 4.0.0 bump, before the app release.

One session on a **real iPhone with iOS 26 or 27** (and one with iOS 17 if available). The simulator cannot do this:
simulated taps are instant, so press states never show, and the Zuper app cannot run on Xcode 27 simulators (GoogleMaps).

**Setup:** install the Gallery (`Gallery/`, scheme ZuperGallery) and a Zuper app build with zuper-swiftui 4.0.0.
Mark each line ✅ / ❌ and add a note or screen recording for anything ❌. Compare with Apple's own apps (Settings, Contacts, Mail).

## 1. Interactions (F22)

Already verified by construction, because native uses Apple's control: Switch, Collapse, Progress, Button, ButtonLink,
EmptyState, InputField typing and focus. Row press colour measured as `systemGray4`, the same as Apple's.

| # | Where (Gallery page or app screen) | Do | Expected (like Apple) | Result |
|---|---|---|---|---|
| 1 | Gallery › List (`-audit List -side zuper`), any row | Press and hold, then release | Grey highlight while pressed. Apple's fades out over about 0.3 s; ours goes away at once (note if it feels abrupt) | |
| 2 | Same, quick tap | Tap a row quickly | A short grey flash is visible | |
| 3 | Gallery › Checks (`-side zuper`) | Tap Checkbox and Radio | Tick appears smoothly (0.15 s); tapping the label also toggles | |
| 4 | Gallery › Alert (`-side zuper`) | Press and hold "Allow", then release | The grey capsule darkens while pressed; label stays solid | |
| 5 | Gallery › Disclosure (`-side zuper`) vs `-side apple` | Open and close | Same chevron rotation and expand animation | |
| 6 | Gallery › Picks (`-side zuper`) | Tap each row | Whole row responds (the app opens its picker) | |
| 7 | App: any screen with a toast | Trigger a toast, then swipe it up | Slides in from the top; swipe up dismisses; reads clearly over the content | |
| 8 | App: a form | Tap a field, type, move to the next field | Keyboard and focus behave like Settings; cursor is blue | |

## 2. VoiceOver (F23)

**Done automatically (6 Dec 2026):** `VoiceOverDumpTests` renders each native component and reads what VoiceOver announces
(label, value, traits, expanded state), next to Apple's own controls. Verified: ListChoice rows ("General, button", checked
rows "selected"), Card header ("heading"), Collapse ("Site Survey, button, collapsed / expanded", the same as Apple's
DisclosureGroup), DropDown ("Priority, High, button"), Switch ("Airplane Mode, on, switch", the same as Apple's Toggle),
Checkbox / Radio ("…, button, selected"), Progress ("45 %", the same as Apple's), Alert and Dialog (title, message, buttons
in order), Badge, KeyValue ("Customer, Priya Raman"), headings. Fixed: **toasts were silent**, now announced (ToastQueue).
**Still needs the device:** #4 (the text field itself), #11 (focus stays inside the dialog), #13 (the announcement is
actually spoken), #14 (long press shows Copy).

Turn on VoiceOver (Settings › Accessibility › VoiceOver). Swipe right through each screen.

| # | Where | Expected spoken | Result |
|---|---|---|---|
| 1 | List rows (ListChoice) | "General, button"; checked rows add "selected" | |
| 2 | Collapse header | "Site Survey, collapsed, button" → "expanded" after double tap | |
| 3 | Card header | "… heading"; reachable with the rotor's Headings | |
| 4 | InputField | "Email, text field, priya@"; the error message is read as a hint | |
| 5 | DropDown | "Priority, High, button" | |
| 6 | Switch | "Airplane Mode, switch, on" (label from `accessibilityLabel:`) | |
| 7 | Checkbox / Radio | "Save card for future payments, button, selected" | |
| 8 | Timeline step | "Booked, January 3, …: Completed" / "Current step" / "Upcoming" | |
| 9 | Progress | "45 percent" (both variants) | |
| 10 | Alert | title, message, then each button | |
| 11 | Dialog | title, message, then each button; focus stays inside the dialog | |
| 12 | Badge / status | the status is said in words, not only shown in colour | |
| 13 | Toast | the message is read once when it appears | |
| 14 | Text selection (`.textSelection`) | long press shows Copy | |

## 3. Key screens in light and dark (F40, colours C3 / C4)

Open each screen in **light** and **dark** mode. Look for: text that is hard to read, a hard-coded colour that no longer
matches the greys or background, translucent greys over photos or maps, anything that looks out of place.

| # | Screen | Light | Dark |
|---|---|---|---|
| 1 | Jobs list | | |
| 2 | Job detail (with custom fields) | | |
| 3 | Create / edit job form | | |
| 4 | Quote / invoice detail | | |
| 5 | Schedule / calendar | | |
| 6 | Chat / messages | | |
| 7 | Customer detail | | |
| 8 | Timesheet | | |
| 9 | Settings / profile | | |
| 10 | Any screen with a map or photos | | |

Report results on Linear IOS-4997. Anything ❌ becomes a fix before the 4.0.0 tag (interactions, VoiceOver) or before the
app release (key screens).
