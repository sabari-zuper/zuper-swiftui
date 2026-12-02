#!/usr/bin/env python3
"""Builds the Zuper iOS Design System guide (static HTML, Apple HIG style) into Docs/site/.

    python3 scripts/build-docs.py
Content: Docs/guide/components.json (one entry per component) + the guide pages below.
Images: the snapshot gallery (Tests/SnapshotTests/__Snapshots__) and Docs/site/images/maestro.
Open Docs/site/index.html in a browser.
"""
import html, json, pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent
SITE = ROOT / "Docs/site"
SNAP = "../../../Tests/SnapshotTests/__Snapshots__"  # relative to Docs/site/components/
COMPONENTS = json.loads((ROOT / "Docs/guide/components.json").read_text())
GROUPS = ["Foundations", "Layout", "Controls", "Feedback", "Status"]
MAESTRO = {p.name.split("-")[0] for p in (SITE / "images/maestro").glob("*.png")}
# Components whose iOS 26 native look is Liquid Glass or a UIKit control (blank in off-screen snapshots).
GLASS = {"Button", "Switch", "Tabs", "EmptyState", "Progress", "Alert", "Dialog"}

CSS = """
:root{--bg:#fff;--side:#f5f5f7;--ink:#1d1d1f;--ink2:#6e6e73;--line:#d2d2d7;--link:#0066cc;--code:#f5f5f7;--accent:#0071e3}
@media(prefers-color-scheme:dark){:root{--bg:#000;--side:#161617;--ink:#f5f5f7;--ink2:#a1a1a6;--line:#424245;--link:#2997ff;--code:#1d1d1f}}
*{box-sizing:border-box}body{margin:0;font:17px/1.47 -apple-system,BlinkMacSystemFont,"SF Pro Text",system-ui,sans-serif;color:var(--ink);background:var(--bg);-webkit-font-smoothing:antialiased}
a{color:var(--link);text-decoration:none}a:hover{text-decoration:underline}
.wrap{display:flex;min-height:100vh}
nav{width:270px;flex:none;background:var(--side);border-right:1px solid var(--line);padding:22px 16px;position:sticky;top:0;height:100vh;overflow:auto}
nav .brand{font:700 19px -apple-system,system-ui;margin:0 8px 16px}nav .brand small{display:block;font:400 12px -apple-system,system-ui,sans-serif;color:var(--ink2)}
nav h4{font:600 12px -apple-system,system-ui,sans-serif;color:var(--ink2);text-transform:none;margin:18px 8px 6px}
nav a{display:block;padding:5px 8px;border-radius:7px;color:var(--ink);font-size:14px}nav a.on{background:var(--accent);color:#fff}
main{flex:1;max-width:980px;padding:48px 56px 96px}
h1{font:700 40px/1.1 -apple-system,"SF Pro Display",system-ui;letter-spacing:-.02em;margin:0 0 10px}
.lede{font-size:21px;color:var(--ink2);margin:0 0 32px}
h2{font:700 28px -apple-system,"SF Pro Display",system-ui;margin:44px 0 12px;letter-spacing:-.01em}
h3{font:600 19px -apple-system,system-ui,sans-serif;margin:28px 0 8px}
p,li{max-width:760px}ul{padding-left:22px}li{margin:4px 0}
code{font:14px ui-monospace,"SF Mono",Menlo,monospace;background:var(--code);padding:1px 5px;border-radius:5px}
pre{background:var(--code);padding:16px 18px;border-radius:12px;overflow:auto;font:14px/1.5 ui-monospace,"SF Mono",Menlo,monospace;max-width:820px}
pre code{background:none;padding:0}
.pill{display:inline-block;font:600 12px -apple-system,system-ui,sans-serif;padding:2px 9px;border-radius:99px;background:var(--code);color:var(--ink2);margin-right:6px}
.facts{display:grid;grid-template-columns:180px 1fr;gap:10px 20px;border-top:1px solid var(--line);padding-top:16px;max-width:860px}
.facts dt{font-weight:600;color:var(--ink2);font-size:15px}.facts dd{margin:0}
.dd{display:grid;grid-template-columns:1fr 1fr;gap:20px;max-width:860px}
.dd div{border-radius:14px;padding:14px 18px;background:var(--code)}
.dd h4{margin:0 0 6px;font-size:15px}.do h4{color:#248a3d}.dont h4{color:#d70015}
.shots{display:flex;gap:18px;flex-wrap:wrap;margin-top:12px}
.shot{flex:0 0 auto;text-align:center;font-size:13px;color:var(--ink2)}
.shot img{width:240px;border-radius:14px;border:1px solid var(--line);display:block;margin-bottom:6px;background:#f2f2f7}
.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(220px,1fr));gap:16px;margin-top:14px}
.card{border:1px solid var(--line);border-radius:16px;padding:16px 18px;color:var(--ink)}
.card b{display:block;font-size:17px;margin-bottom:4px}.card span{color:var(--ink2);font-size:14px}
.note{border-left:4px solid var(--accent);background:var(--code);padding:12px 16px;border-radius:8px;max-width:820px}
table{border-collapse:collapse;max-width:900px;font-size:15px}td,th{border-bottom:1px solid var(--line);padding:8px 10px;text-align:left;vertical-align:top}th{color:var(--ink2);font-weight:600}
"""


def nav(active, depth):
    up = "../" * depth
    out = [f'<div class="brand">Zuper Design System<small>iOS · native variant · 3.1.0</small></div>', "<h4>Guide</h4>"]
    for slug, title in PAGES:
        cls = ' class="on"' if active == slug else ""
        out.append(f'<a{cls} href="{up}{slug}.html">{title}</a>')
    for g in GROUPS:
        out.append(f"<h4>{g}</h4>")
        for c in [c for c in COMPONENTS if c["group"] == g]:
            cls = ' class="on"' if active == c["name"] else ""
            out.append(f'<a{cls} href="{up}components/{c["name"]}.html">{c["name"]}</a>')
    return "\n".join(out)


def page(title, body, active, depth=0):
    return f"""<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>{html.escape(title)} · Zuper Design System</title><style>{CSS}</style></head>
<body><div class="wrap"><nav>{nav(active, depth)}</nav><main>{body}</main></div></body></html>"""


def esc(s):
    return html.escape(s)


def component_page(c):
    n = c["name"]
    shots = []
    if n in GLASS:
        # Off-screen snapshots can't draw Liquid Glass: show the real-simulator captures instead, plus the
        # iOS 17 fallback from the snapshot gallery.
        for m in ("light", "dark", "accessibility"):
            shots.append(f'<div class="shot"><img src="../images/maestro/{n}-native-{m}.png" loading="lazy">Native · {m} (iOS 26, device)</div>')
        shots.append(f'<div class="shot"><img src="{SNAP}/iOS17/native/test_{c["snapshot"]}.light.png" loading="lazy">Native · iOS 17 fallback</div>')
        shots.append(f'<div class="shot"><img src="{SNAP}/iOS26/zuper/test_{c["snapshot"]}.light.png" loading="lazy">Zuper (default) · light</div>')
    for label, path in ([] if n in GLASS else [("Native · light", f"{SNAP}/iOS26/native/test_{c['snapshot']}.light.png"),
                        ("Native · dark", f"{SNAP}/iOS26/native/test_{c['snapshot']}.dark.png"),
                        ("Native · accessibility", f"{SNAP}/iOS26/native/test_{c['snapshot']}.accessibility.png"),
                        ("Zuper (default) · light", f"{SNAP}/iOS26/zuper/test_{c['snapshot']}.light.png")]):
        shots.append(f'<div class="shot"><img src="{path}" alt="{esc(n)} {esc(label)}" loading="lazy">{esc(label)}</div>')
    if c.get("extra"):
        shots.append(f'<div class="shot"><img src="{SNAP}/iOS26/native/test_{c["extra"]}.light.png" loading="lazy">Native · new in 3.1.0</div>')
    real = ""
    if n in MAESTRO and n not in GLASS:
        imgs = "".join(f'<div class="shot"><img src="../images/maestro/{p.name}" loading="lazy">{esc(p.stem.split("-", 1)[1].replace("-", " · "))}</div>'
                       for p in sorted((SITE / "images/maestro").glob(f"{n}-*.png")))
        real = f"""<h3>On a real device</h3><p>Liquid Glass and system controls only render on a real screen. These are from
the Gallery app on the iOS 26.5 simulator (Maestro).</p><div class="shots">{imgs}</div>"""
    li = lambda xs: "".join(f"<li>{esc(x)}</li>" for x in xs)
    return page(n, f"""
<span class="pill">{esc(c['group'])}</span>
<h1>{esc(n)}</h1><p class="lede">{esc(c['summary'])}</p>
<dl class="facts">
<dt>Apple equivalent</dt><dd>{esc(c['apple'])}</dd>
<dt>Native variant</dt><dd>{esc(c['native'])}</dd>
<dt>Accessibility</dt><dd>{esc(c['a11y'])}</dd>
</dl>
<h2>When to use it</h2><ul>{li(c['use'])}</ul>
<h3>When to use the Apple control directly</h3><p>{esc(c['apple_direct'])}</p>
<h2>Best practices</h2>
<div class="dd"><div class="do"><h4>Do</h4><ul>{li(c['do'])}</ul></div><div class="dont"><h4>Don't</h4><ul>{li(c['dont'])}</ul></div></div>
<h2>Usage</h2>
<pre><code>{esc(c['code'])}

// Native: set once on any container; every Zuper component inside follows it.
SomeScreen()
    .zuperVariant(.native)</code></pre>
<h2>Appearance</h2>
<p>Each component's own preview states (<code>{esc(c['snapshot'])}Previews.snapshot</code>) on iOS 26.5, from the snapshot gallery.
The Zuper default is proved pixel-identical to 3.0.13 by the snapshot test.</p>
<div class="shots">{''.join(shots)}</div>
{real}""", n, depth=1)


GUIDE = {}
PAGES = [("index", "Introduction"), ("getting-started", "Getting started"), ("variants", "Variants"),
         ("typography", "Typography"), ("color", "Color"), ("layout", "Layout and metrics"),
         ("liquid-glass", "Liquid Glass"), ("accessibility", "Accessibility"), ("testing", "Testing"),
         ("contributing", "Adding or changing a component"), ("decisions", "Decisions")]

cards = lambda g: "".join(f'<a class="card" href="components/{c["name"]}.html"><b>{esc(c["name"])}</b><span>{esc(c["summary"])}</span></a>'
                          for c in COMPONENTS if c["group"] == g)
GUIDE["index"] = f"""<h1>Zuper Design System</h1>
<p class="lede">One set of components for the Zuper iOS app that looks like Zuper today and like iOS itself when you ask it to.</p>
<p>Every component has two variants. <b>Zuper</b> is the default and is unchanged from 3.0.13, so existing screens never move.
<b>Native</b> renders with Apple's own controls, text styles, semantic colours and, on iOS 26, Liquid Glass, following the
iOS 26 Human Interface Guidelines. A screen opts in with one line.</p>
<h2>Principles</h2>
<h3>Native first</h3><p>Where Apple has a control, the native variant uses it: <code>Toggle</code>, <code>Picker</code>,
<code>DisclosureGroup</code>, <code>LabeledContent</code>, <code>ProgressView</code>, <code>ContentUnavailableView</code>,
the glass button styles. Where Apple has none (badges, toasts, timelines), the layout stays and everything else (fonts,
colours, metrics) comes from the system.</p>
<h3>Zuper is still the single entry point</h3><p>Screens use <code>Zuper.*</code> components, not raw SwiftUI controls, so a change
in one place reaches every screen and the app keeps one vocabulary (CLAUDE.md rule 8). The native look is a variant of the
component, not a fork of it.</p>
<h3>No drift</h3><p>The native variant reads only system values: text styles, <code>.label</code>, <code>.separator</code>,
system fills, system controls. When Apple changes iOS (as iOS 26 did with section headers and glass), native screens follow
without a code change. The one exception, the list-section corner radius, is a measured constant and is listed under
<a href="decisions.html">Decisions</a>.</p>
<h3>Opt in, screen by screen</h3><p>Nothing changes until a screen sets <code>.zuperVariant(.native)</code>. Move a screen behind
a feature flag, ship, then move the next.</p>
<h2>Components</h2>
{''.join(f'<h3>{g}</h3><div class="grid">{cards(g)}</div>' for g in GROUPS)}"""

GUIDE["getting-started"] = """<h1>Getting started</h1><p class="lede">Turn a screen native in one line.</p>
<h2>Add the package</h2><p>The app already depends on <code>zuper-swiftui</code> (<code>from: "3.0.0"</code>); 3.1.0 adds the variant
without changing any existing API.</p>
<h2>Opt a screen in</h2><pre><code>import Zuper

struct CustomFieldsView: View {
    var body: some View {
        ScrollView {
            Card(contentLayout: .fill, style: .grouped) {
                KeyValue("Roof type", value: "Asphalt shingle")
                Separator()
                KeyValue("Website") { Link("zuper.co", destination: url) }
            }
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .zuperVariant(.native)          // every Zuper component inside is native
    }
}</code></pre>
<h2>Behind a feature flag</h2><pre><code>.zuperVariant(isNativeCustomFieldsEnabled ? .native : .zuper)</code></pre>
<p>Read the flag once per screen. Flag off renders exactly what the screen shows today.</p>
<h2>Mixing</h2><p>The environment value flows down, so a child can override it: <code>.zuperVariant(.zuper)</code> on one subview keeps the
Zuper look there. Don't mix on purpose inside one card; match sibling views (ui.md rule 6).</p>"""

GUIDE["variants"] = """<h1>Variants</h1><p class="lede">How the two looks are selected.</p>
<pre><code>public enum ZuperVariant { case zuper, native }       // default: .zuper

extension EnvironmentValues { @Entry var zuperVariant: ZuperVariant = .zuper }

extension View { func zuperVariant(_ variant: ZuperVariant) -> some View }</code></pre>
<p>Each component reads <code>@Environment(\\.zuperVariant)</code> and draws its native body when it is <code>.native</code>. This is the
same mechanism SwiftUI uses for <code>.labeledContentStyle</code> and <code>.disclosureGroupStyle</code>: set once, every
descendant follows.</p>
<div class="note">The <code>.zuper</code> body is never touched by native work. Where a component needed different modifiers
(Alert, Dialog, InputField, TileGroup), the Zuper path keeps the exact 3.0.13 modifiers in a small private
<code>ViewModifier</code>, and the snapshot test proves the pixels did not move.</div>"""

GUIDE["typography"] = """<h1>Typography</h1><p class="lede">Text styles, not point sizes.</p>
<p><code>TextSize</code> mirrors Apple's text styles one to one. The native variant renders them with
<code>Font.system(textStyle, weight:)</code>, so Dynamic Type follows Apple's curve (including the accessibility sizes, hyphenation
and leading). The Zuper variant keeps SF Pro at fixed sizes scaled by Zuper's ratio table.</p>
<table><tr><th>TextSize</th><th>Use</th><th>Default weight (native)</th></tr>
<tr><td>.largeTitle / .title / .title2 / .title3</td><td>Screen and section titles (use Heading)</td><td>regular</td></tr>
<tr><td>.headline</td><td>Card titles, emphasised rows</td><td>semibold</td></tr>
<tr><td>.body</td><td>Primary content, row titles, values</td><td>regular</td></tr>
<tr><td>.callout / .subheadline</td><td>Secondary content, labels above values</td><td>regular</td></tr>
<tr><td>.footnote / .caption / .caption2</td><td>Descriptions, metadata, badges</td><td>regular</td></tr></table>
<h3>Rules</h3><ul><li>Pick the style by role. Never <code>.font(.system(size:))</code> in app UI.</li>
<li><code>.custom(size)</code> keeps Zuper scaling even in native: avoid it.</li>
<li>Let text wrap; at accessibility sizes stack label and value (KeyValue and ListChoice do this).</li></ul>"""

GUIDE["color"] = """<h1>Color</h1><p class="lede">Semantic in native, tokens in Zuper.</p>
<table><tr><th>Role</th><th>Zuper token</th><th>Native</th></tr>
<tr><td>Primary text</td><td>inkDark</td><td>.label</td></tr>
<tr><td>Secondary text</td><td>inkNormal</td><td>.secondaryLabel</td></tr>
<tr><td>Tertiary / placeholder</td><td>inkLight</td><td>.tertiaryLabel</td></tr>
<tr><td>Separator</td><td>cloudNormal</td><td>.separator</td></tr>
<tr><td>Grouped surface</td><td>secondarySystemGroupedBackground</td><td>same</td></tr>
<tr><td>Fills (fields, chips, placeholders)</td><td>cloud tokens</td><td>.tertiarySystemFill / .secondarySystemFill / .systemFill</td></tr>
<tr><td>Info / success / warning / critical</td><td>blue / green / orange / red Normal</td><td>.systemBlue / .systemGreen / .systemOrange / .systemRed</td></tr>
<tr><td>Links, primary actions</td><td>product / blue tokens</td><td>the app tint</td></tr></table>
<p>Semantic colours adapt to dark mode and Increase Contrast. In 3.0.13 Zuper's Ink Normal is <code>#F5F5F5</code> in dark mode,
so secondary text has almost no contrast with primary; the native variant fixes this.</p>
<div class="note">Explicit colours you pass (<code>.custom(...)</code>, a Separator colour, a ButtonLink custom style) are always kept.</div>"""

GUIDE["layout"] = """<h1>Layout and metrics</h1><p class="lede">System metrics, plus one measured constant.</p>
<ul><li>Tap targets at least 44 × 44 pt (ListChoice, ButtonLink buttons, Button, Tag).</li>
<li>Row separators start where the text starts.</li>
<li><b>Section corner radius</b>: SwiftUI has no API for the inset-grouped List section radius, so it was measured on the
simulators: <b>24 pt on iOS 26.5</b>, <b>10 pt on iOS 17.5</b> (<code>NativeMetrics.sectionCornerRadius</code>). Card, Tile,
TileGroup and Alert use it so they sit next to native lists without a seam.</li>
<li>Spacing tokens (<code>.small</code>, <code>.medium</code>…) are unchanged in both variants.</li></ul>"""

GUIDE["liquid-glass"] = """<h1>Liquid Glass</h1><p class="lede">For controls and navigation, never for content.</p>
<p>iOS 26 draws controls and navigation in Liquid Glass. The native variant uses it where Apple does, and nowhere else.</p>
<table><tr><th>Component</th><th>iOS 26</th><th>Before iOS 26</th></tr>
<tr><td>Button</td><td>.glassProminent / .glass</td><td>.borderedProminent / .bordered</td></tr>
<tr><td>Tabs</td><td>segmented Picker (system glass selection)</td><td>segmented Picker</td></tr>
<tr><td>Switch</td><td>Toggle (system)</td><td>Toggle</td></tr>
<tr><td>Toast, Dialog</td><td>glass surface</td><td>.regularMaterial / grouped background</td></tr>
<tr><td>Card, Tile, Alert, rows</td><td>no glass (content)</td><td>no glass</td></tr></table>
<h3>Rules</h3><ul><li>Never add your own <code>.glassEffect</code> around a Zuper control: it already has the right one.</li>
<li>Don't put glass on cards or list content (HIG).</li>
<li>Group adjacent glass controls in a <code>GlassEffectContainer</code> (glass cannot sample other glass).</li>
<li>Always behind <code>#available(iOS 26, *)</code>; the package handles the fallback for you.</li></ul>"""

GUIDE["accessibility"] = """<h1>Accessibility</h1><p class="lede">Native gives you most of it for free.</p>
<ul><li><b>Dynamic Type</b>: native text and icons follow Apple's curve up to AX5. Rows stack at accessibility sizes.</li>
<li><b>Contrast</b>: semantic colours keep hierarchy in dark mode and with Increase Contrast.</li>
<li><b>VoiceOver</b>: native controls bring their own traits (Toggle state, DisclosureGroup expanded state, segmented
selection, selected checkmarks). KeyValue reads label and value together.</li>
<li><b>Never colour alone</b>: errors keep their message, statuses keep their icon and text.</li>
<li><b>Motion</b>: native skeletons don't shimmer; system controls respect Reduce Motion.</li></ul>"""

GUIDE["testing"] = """<h1>Testing</h1><p class="lede">Two tools, each for what it does best.</p>
<h2>Snapshot gallery (every component, every case)</h2>
<p><code>Tests/SnapshotTests/GalleryTests</code> renders each component's own preview states in light, dark and AX3, for both
variants, on iOS 26 (402 pt) and iOS 17 (375 pt). The <code>.zuper</code> images were recorded on 3.0.13 before any variant
work, so a passing run proves the default look did not change by a single pixel.</p>
<pre><code>scripts/gallery.sh                  # compare everything on iOS 26.5 + 17.5
scripts/gallery.sh native Collapse  # re-record .native for one component, then compare
python3 scripts/compare-sheet.py    # before | after sheets in /tmp/zsw-evidence</code></pre>
<h2>Maestro on a real simulator (glass and system controls)</h2>
<p>Off-screen snapshots cannot draw Liquid Glass or UIKit-backed controls. The Gallery app (<code>Gallery/</code>) shows any
component in either variant; Maestro screenshots it on the simulator.</p>
<pre><code>cd Gallery &amp;&amp; tuist generate --no-open &amp;&amp; cd ..
xcodebuild -project Gallery/ZuperGallery.xcodeproj -scheme ZuperGallery \\
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' -derivedDataPath /tmp/zsw-gallery build
scripts/maestro-capture.sh &lt;sim-udid&gt; native light Button Switch Tabs
python3 scripts/maestro-sheet.py Button Switch Tabs</code></pre>"""

GUIDE["contributing"] = """<h1>Adding or changing a component</h1><p class="lede">How to keep the design system native without drift.</p>
<ol>
<li><b>Find Apple's equivalent first</b> (HIG and SwiftUI). If one exists, the native variant must be built on it.</li>
<li><b>Read the variant</b>: <code>@Environment(\\.zuperVariant) private var variant</code>; split the body into a native and a Zuper path.</li>
<li><b>Leave the Zuper path byte-for-byte alone.</b> If modifiers must differ, wrap the original chain in a private
<code>ViewModifier</code>. Beware: <code>.font(nil)</code> and <code>.foregroundColor(nil)</code> are not no-ops.</li>
<li><b>Native values come from the system</b>: text styles, semantic colours, system fills, system controls. A constant is
allowed only when SwiftUI has no API; measure it, put it in <code>NativeMetrics</code>, and note it under Decisions.</li>
<li><b>API changes are additive.</b> New parameters have defaults; existing inits keep compiling.</li>
<li><b>New cases go in an <code>additions</code> preview</b> with its own gallery test, so the 3.0.13 images stay a valid baseline.</li>
<li><b>Run the gallery on both OS versions</b>; for glass or UIKit-backed controls also run Maestro.</li>
<li><b>Update this guide</b>: the component's entry in <code>Docs/guide/components.json</code>, then <code>python3 scripts/build-docs.py</code>.</li>
</ol>"""

GUIDE["decisions"] = """<h1>Decisions</h1><p class="lede">Choices that need a human, and constants that aren't from an API.</p>
<table><tr><th>ID</th><th>Decision</th><th>Why</th><th>Status</th></tr>
<tr><td>N1</td><td>Checkbox and Radio use the iOS selection indicator (<code>checkmark.circle.fill</code> / <code>circle</code>).</td>
<td>iOS has no checkbox or radio; this is the iOS selection pattern (Reminders, Photos, Mail). Radio is used standalone in the app, so the off state stays visible.</td><td>Approved (Sabari, 2 Dec 2026)</td></tr>
<tr><td>N2</td><td>InputField / DropDown: <code>tertiarySystemFill</code>, 12 pt continuous radius, no focus ring, red / orange outline only with an error / warning message.</td>
<td>Standalone iOS fields are filled, without a focus ring; the error keeps its message so it is never colour alone. The 12 pt radius is a design choice (unverified against a system value).</td><td>For review</td></tr>
<tr><td>M1</td><td>Section corner radius 24 pt (iOS 26) / 10 pt (iOS 17).</td><td>Measured from Settings on the 26.5 / 17.5 simulators; no API.</td><td>Re-measure on new iOS</td></tr>
<tr><td>M2</td><td>ListChoice / Tile press highlight <code>systemGray4</code>.</td><td>Close to a selected List row; exact shade unverified.</td><td>Unverified</td></tr>
<tr><td>M3</td><td>Switch tint system green set explicitly.</td><td>The app's global black tint would colour the switch (same as IOS-4937 D2).</td><td>Done</td></tr>
<tr><td>K1</td><td>KeyValue key uses <code>valueSize</code> in the Zuper variant (pre-existing); <code>keySize</code> is unused.</td>
<td>Changing it moves every Zuper KeyValue; the native variant uses its own sizes.</td><td>Follow-up</td></tr>
<tr><td>C1</td><td><code>Color.separator</code> says it maps to <code>.separator</code> but is opaque Cloud Normal (pre-existing).</td>
<td>Changing the token moves every Zuper separator; native uses the system colour.</td><td>Follow-up</td></tr>
</table>"""

(SITE / "components").mkdir(parents=True, exist_ok=True)
for slug, title in PAGES:
    (SITE / f"{slug}.html").write_text(page(title, GUIDE[slug], slug))
for c in COMPONENTS:
    (SITE / "components" / f"{c['name']}.html").write_text(component_page(c))
print(f"{len(PAGES)} guide pages, {len(COMPONENTS)} component pages -> {SITE}")
