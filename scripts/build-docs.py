#!/usr/bin/env python3
"""Builds the Zuper iOS Design System guide (static HTML, Apple HIG style) into Docs/site/.

    python3 scripts/build-docs.py
Content: Docs/guide/components.json (one entry per component: summary, best practices, code), Docs/guide/meta.json
(status, app usage, parity, specs, VoiceOver, related, change log) + the guide pages below.
Images: the snapshot gallery (Tests/SnapshotTests/__Snapshots__) and Docs/site/images/maestro.
Open Docs/site/index.html in a browser.
"""
import html, json, pathlib, subprocess

ROOT = pathlib.Path(__file__).resolve().parent.parent
# The guide shows the latest release tag (code releases only; docs-only changes go to main without a tag).
# Set ZSW_VERSION when building the pages for a release that isn't tagged yet (the tag comes with the merge).
VERSION = __import__("os").environ.get("ZSW_VERSION") or subprocess.run(
    ["git", "describe", "--tags", "--abbrev=0", "--match", "[0-9]*"], cwd=ROOT, capture_output=True, text=True).stdout.strip() or "4.0.0"
SITE = ROOT / "Docs/site"
SNAP = "../../../Tests/SnapshotTests/__Snapshots__"  # relative to Docs/site/components/
COMPONENTS = json.loads((ROOT / "Docs/guide/components.json").read_text())
META = json.loads((ROOT / "Docs/guide/meta.json").read_text())
GROUPS = ["Foundations", "Layout", "Controls", "Feedback", "Status"]
MAESTRO = {p.name.split("-")[0] for p in (SITE / "images/maestro").glob("*.png")}
# Components whose iOS 26 native look is Liquid Glass or a UIKit control (blank in off-screen snapshots).
# Drawn by UIKit even in .zuper (since S1): the snapshot gallery can't render them faithfully.
REAL_ONLY = {"Switch"}
GLASS = {"EmptyState", "Progress", "Alert", "Dialog"}
# Audit pages (Gallery/Sources/AuditPages.swift): the same screen built with Apple's SwiftUI controls and with Zuper
# .native, captured on the simulators (scripts/audit-capture.sh, then scripts/audit-export.py).
AUDIT = {"ListChoice": "Rows", "KeyValue": "Values", "Separator": "List", "Switch": "Switches", "Card": "Sections", "InputField": "Form",
         "DropDown": "Picks", "Collapse": "Disclosure", "Button": "Buttons", "ButtonLink": "Links",
          "Progress": "Progress", "Checkbox": "Checks", "Text": "Text", "Heading": "Text",
         "EmptyState": "Empty", "Dialog": "Alert", "Alert": "Inline", "Skeleton": "Redact", "Icon": "Icons", "BadgeList": "BL", "Radio": "Checks"}
AUDIT_SETS = [("iOS27", "light", "iOS 27.2 · light"), ("iOS27", "dark", "iOS 27.2 · dark"),
              ("iOS27", "accessibility", "iOS 27.2 · accessibility XL"), ("iOS26", "light", "iOS 26.5 · light"),
              ("iOS17", "light", "iOS 17.5 · light")]

CSS = """
:root{--bg:#fff;--side:#fbfbfd;--ink:#1d1d1f;--ink2:#6e6e73;--ink3:#86868b;--line:#d2d2d7;--line2:#e8e8ed;--link:#0066cc;
--code:#f5f5f7;--card:#f5f5f7;--accent:#0071e3;--ok:#1d8a3a;--warn:#b25000;--bad:#d70015}
@media(prefers-color-scheme:dark){:root{--bg:#000;--side:#0b0b0c;--ink:#f5f5f7;--ink2:#a1a1a6;--ink3:#86868b;--line:#38383a;--line2:#2c2c2e;
--link:#2997ff;--code:#1c1c1e;--card:#1c1c1e;--accent:#0a84ff;--ok:#30d158;--warn:#ff9f0a;--bad:#ff453a}}
*{box-sizing:border-box}html{scroll-behavior:smooth}
body{margin:0;font:17px/1.47059 -apple-system,BlinkMacSystemFont,"SF Pro Text","Helvetica Neue",system-ui,sans-serif;letter-spacing:-.022em;
color:var(--ink);background:var(--bg);-webkit-font-smoothing:antialiased}
a{color:var(--link);text-decoration:none}a:hover{text-decoration:underline}
.top{position:sticky;top:0;z-index:5;height:52px;display:flex;align-items:center;gap:14px;padding:0 22px;background:color-mix(in srgb,var(--bg) 80%,transparent);
backdrop-filter:saturate(180%) blur(20px);-webkit-backdrop-filter:saturate(180%) blur(20px);border-bottom:1px solid var(--line2);font-size:14px}
.top b{font:600 17px -apple-system,"SF Pro Display",system-ui;letter-spacing:-.02em;color:var(--ink)}.top span{color:var(--ink2)}
.wrap{display:grid;grid-template-columns:272px minmax(0,1fr) 220px;min-height:calc(100vh - 52px)}
nav{background:var(--side);border-right:1px solid var(--line2);padding:18px 14px 40px;position:sticky;top:52px;height:calc(100vh - 52px);overflow:auto}
nav input{width:100%;font:15px -apple-system,system-ui;padding:8px 12px;border-radius:10px;border:1px solid var(--line);background:var(--bg);color:var(--ink);margin:0 0 14px}
nav h4{font:600 12px -apple-system,system-ui;color:var(--ink3);letter-spacing:0;margin:20px 10px 6px;text-transform:none}
nav a{display:flex;justify-content:space-between;align-items:center;padding:5px 10px;border-radius:8px;color:var(--ink);font-size:14px;letter-spacing:-.01em}
nav a:hover{background:var(--line2);text-decoration:none}nav a.on{background:var(--accent);color:#fff}
nav a i{font-style:normal;font-size:11px;color:var(--ink3)}nav a.on i{color:#fff}
main{padding:56px 64px 120px;max-width:820px;width:100%;justify-self:center}
.toc{position:sticky;top:52px;height:calc(100vh - 52px);overflow:auto;padding:56px 22px 40px 0;font-size:13px}
.toc b{display:block;font-weight:600;color:var(--ink2);margin-bottom:10px;font-size:12px}
.toc a{display:block;color:var(--ink2);padding:4px 0 4px 12px;border-left:1px solid var(--line2);letter-spacing:-.01em}.toc a:hover{color:var(--ink);text-decoration:none}
.eyebrow{font:600 14px -apple-system,system-ui;color:var(--ink2);margin:0 0 8px;letter-spacing:-.01em}
h1{font:700 48px/1.08 -apple-system,"SF Pro Display",system-ui;letter-spacing:-.03em;margin:0 0 18px}
.lede{font:400 21px/1.38 -apple-system,"SF Pro Display",system-ui;letter-spacing:-.02em;color:var(--ink2);margin:0 0 30px}
h2{font:700 32px/1.125 -apple-system,"SF Pro Display",system-ui;letter-spacing:-.02em;margin:64px 0 18px;padding-top:28px;border-top:1px solid var(--line2)}
h3{font:600 21px/1.2 -apple-system,"SF Pro Display",system-ui;letter-spacing:-.02em;margin:34px 0 10px}
p,li{max-width:690px}ul{padding-left:22px}li{margin:6px 0}
p.rule{margin:0 0 18px}p.rule b{color:var(--ink)}
code{font:15px ui-monospace,"SF Mono",Menlo,monospace;background:var(--code);padding:2px 6px;border-radius:6px;letter-spacing:0}
pre{background:var(--code);padding:20px 22px;border-radius:18px;overflow:auto;font:14px/1.6 ui-monospace,"SF Mono",Menlo,monospace;letter-spacing:0;margin:18px 0}
pre code{background:none;padding:0;font-size:14px}
.status{display:inline-flex;align-items:center;gap:6px;font:600 12px -apple-system,system-ui;letter-spacing:0;padding:4px 10px;border-radius:99px;
background:var(--card);color:var(--ink2);margin:0 8px 18px 0}
.status.Stable{color:var(--ok)}.status.Deprecated{color:var(--warn)}.status.Removed{color:var(--bad)}
.status::before{content:"";width:7px;height:7px;border-radius:50%;background:currentColor}
.hero{margin:6px 0 10px;border-radius:22px;overflow:hidden;background:var(--card);border:1px solid var(--line2)}
.hero img{width:100%;display:block}
.caption{font-size:14px;color:var(--ink2);margin:8px 0 24px}
.facts{display:grid;grid-template-columns:repeat(3,1fr);gap:12px;margin:26px 0 8px;max-width:760px}
.facts div{background:var(--card);border-radius:16px;padding:14px 16px}.facts dt{font:600 12px -apple-system,system-ui;color:var(--ink3);margin-bottom:4px;letter-spacing:0}
.facts dd{margin:0;font-size:15px;line-height:1.35}
table{border-collapse:collapse;width:100%;max-width:760px;font-size:15px;margin:14px 0}td,th{border-bottom:1px solid var(--line2);padding:11px 12px 11px 0;text-align:left;vertical-align:top}
th{color:var(--ink2);font-weight:600;font-size:13px}td:first-child{font-weight:500;width:34%}
.dd{display:grid;grid-template-columns:1fr 1fr;gap:16px;max-width:760px;margin:10px 0}
.dd div{border-radius:18px;padding:18px 20px;background:var(--card)}.dd h4{margin:0 0 8px;font-size:15px}.do h4{color:var(--ok)}.dont h4{color:var(--bad)}
.dd ul{margin:0;padding-left:18px}.dd li{font-size:15px}
.shots{display:flex;gap:16px;flex-wrap:wrap;margin-top:14px}.shot{flex:0 0 auto;text-align:center;font-size:13px;color:var(--ink2)}
.shot img{width:230px;border-radius:18px;border:1px solid var(--line2);display:block;margin-bottom:8px;background:var(--card)}
.pair{margin:16px 0 26px;font-size:13px;color:var(--ink2)}.pair img{width:100%;max-width:760px;border-radius:18px;border:1px solid var(--line2);display:block;margin-bottom:8px}
.pairs{display:grid;grid-template-columns:1fr 1fr;gap:18px;max-width:760px}.pairs .pair{margin:0}
.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(220px,1fr));gap:14px;margin-top:16px}
.card{border-radius:18px;padding:18px 20px;overflow:hidden;color:var(--ink);background:var(--card);transition:transform .15s}.card:hover{text-decoration:none;transform:translateY(-2px)}
.thumb{aspect-ratio:3/2;margin:-18px -20px 16px;overflow:hidden;background:#f2f2f7;border-bottom:1px solid var(--line2)}.thumb img{width:100%;height:100%;object-fit:cover;object-position:top;display:block}
.card b{display:block;font-size:17px;margin-bottom:4px;letter-spacing:-.02em}.card span{color:var(--ink2);font-size:14px;line-height:1.4;display:block}
.card .status{margin:10px 0 0}
.swatches{display:grid;grid-template-columns:repeat(3,1fr);gap:14px;max-width:760px;margin:12px 0 18px}.sw{background:var(--card);border-radius:18px;padding:16px}.sw span{display:inline-block;width:48%;height:56px;border-radius:12px;margin:0 2% 10px 0}.sw b{display:block;font-size:15px}.sw small{color:var(--ink2);font-size:12px}.sw p{font-size:14px;margin:8px 0 0;color:var(--ink2)}
i.c{display:inline-block;width:12px;height:12px;border-radius:3px;border:1px solid var(--line);vertical-align:-1px;margin-right:2px}
main:has(table.cc){max-width:1180px}table.cc{max-width:none;font-size:13px}table.cc td,table.cc th{padding:8px 8px 8px 0;vertical-align:middle}table.cc td:first-child{width:auto}
.cc-tile{width:64px;height:40px;border-radius:10px;padding:6px;border:1px solid var(--line2)}.cc-tile.light{background:#fff}.cc-tile.dark{background:#1C1C1E}
.cc-tile span{display:block;width:100%;height:100%;border-radius:6px;box-shadow:inset 0 0 0 1px rgba(128,128,128,.25)}td small{color:var(--ink2);font-size:11px}
.cc-none{color:var(--ink3);font-size:11px}.cc-same{color:var(--ok);font-weight:600}.cc-close{color:#34a853;font-weight:600}.cc-noticeable{color:var(--warn);font-weight:600}.cc-different{color:var(--bad);font-weight:600}.cc-brand{color:var(--ink2);font-weight:600}
details summary{cursor:pointer;color:var(--link);margin:6px 0 14px;font-size:14px}
.note{border-radius:16px;background:var(--card);padding:16px 20px;max-width:760px;font-size:15px}
.footer{margin-top:80px;padding-top:20px;border-top:1px solid var(--line2);font-size:12px;color:var(--ink3)}
@media(max-width:1180px){.wrap{grid-template-columns:260px minmax(0,1fr)}.toc{display:none}}
@media(max-width:760px){.pairs{grid-template-columns:1fr}.wrap{display:block}nav{position:static;height:auto}main{padding:32px 20px 80px}h1{font-size:36px}.facts,.dd{grid-template-columns:1fr}}
"""


STATUS = {n: v.get("status", "Stable") for n, v in META["components"].items()}


def nav(active, depth):
    up = "../" * depth
    out = ['<input type="search" placeholder="Search" oninput="filterNav(this.value)" aria-label="Search the guide">', "<h4>Guide</h4>"]
    for slug, title in PAGES:
        cls = ' class="on"' if active == slug else ""
        out.append(f'<a{cls} href="{up}{slug}.html">{title}</a>')
    for g in GROUPS:
        out.append(f"<h4>{g}</h4>")
        for c in [c for c in COMPONENTS if c["group"] == g]:
            cls = ' class="on"' if active == c["name"] else ""
            badge = "<i>Deprecated</i>" if STATUS.get(c["name"]) == "Deprecated" else ""
            out.append(f'<a{cls} href="{up}components/{c["name"]}.html">{c["name"]}{badge}</a>')
    return "\n".join(out)


JS = """
function filterNav(q){q=q.toLowerCase();document.querySelectorAll('nav a').forEach(a=>{a.style.display=a.textContent.toLowerCase().includes(q)?'':'none'});
document.querySelectorAll('nav h4').forEach(h=>{let n=h.nextElementSibling,any=false;while(n&&n.tagName==='A'){if(n.style.display!=='none')any=true;n=n.nextElementSibling}h.style.display=any?'':'none'})}
window.addEventListener('DOMContentLoaded',()=>{const t=document.querySelector('.toc');if(!t)return;const hs=[...document.querySelectorAll('main h2')];
if(!hs.length){t.remove();return}t.innerHTML='<b>On this page</b>'+hs.map((h,i)=>{if(!h.id)h.id='s'+i+'-'+h.textContent.toLowerCase().replace(/[^a-z0-9]+/g,'-');return '<a href="#'+h.id+'">'+h.textContent+'</a>'}).join('')})
"""


def page(title, body, active, depth=0):
    up = "../" * depth
    body = body.replace("{VERSION}", VERSION)  # guide pages are plain strings
    return f"""<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>{html.escape(title)} · Zuper Design System</title><style>{CSS}</style><script>{JS}</script></head>
<body><header class="top"><a href="{up}index.html"><b>Zuper Design System</b></a><span>iOS · {VERSION} · default and native</span></header>
<div class="wrap"><nav>{nav(active, depth)}</nav><main>{body}<div class="footer">Zuper Design System for iOS · zuper-swiftui {VERSION} · generated from Docs/guide by scripts/build-docs.py</div></main><aside class="toc"></aside></div></body></html>"""


def esc(s):
    return html.escape(s)


def hero_image(name):
    """The iOS 27 pair cropped to its content (no empty screen below the last row), like the HIG's figures."""
    from PIL import Image, ImageChops
    src = SITE / f"images/audit/{AUDIT[name]}-iOS27-light.jpg"
    out = SITE / "images/hero" / f"{name}.jpg"
    out.parent.mkdir(parents=True, exist_ok=True)
    im = Image.open(src).convert("RGB")
    w, h = im.size
    bg = Image.new("RGB", im.size, im.getpixel((w // 4, h - 4)))
    box = ImageChops.difference(im, bg).convert("L").point(lambda v: 255 if v > 18 else 0).crop((0, 30, w, h)).getbbox()
    bottom = min(h, (box[3] + 30 + 24) if box else h)
    im.crop((0, 0, w, max(bottom, int(w * 0.45)))).save(out, quality=88)
    return f"images/hero/{name}.jpg"


def component_page(c):
    n = c["name"]
    shots = []
    if n in REAL_ONLY:
        # UIKit-backed control: off-screen snapshots lose parts of it (the switch knob), so only real captures.
        shots = []
    elif n in GLASS:
        # Off-screen snapshots can't draw Liquid Glass: the real-simulator captures are under "Compared with
        # Apple" (or, without an audit page, the Maestro captures); here the iOS 17 fallback and the Zuper look.
        if n not in AUDIT:
            for m in ("light", "dark", "accessibility"):
                shots.append(f'<div class="shot"><img src="../images/maestro/{n}-native-{m}.png" loading="lazy">Native · {m} (iOS 26, device)</div>')
        shots.append(f'<div class="shot"><img src="{SNAP}/iOS17/native/test_{c["snapshot"]}.light.png" loading="lazy">Native · iOS 17 fallback</div>')
        shots.append(f'<div class="shot"><img src="{SNAP}/iOS26/zuper/test_{c["snapshot"]}.light.png" loading="lazy">Zuper (default) · light</div>')
    # Form rows have no box of their own: show the native cases inside a Card (the additions preview), as the app
    # uses them; the raw states (written for the boxed Zuper fields) only for the Zuper look.
    native_snap = c.get("native_snapshot", c["snapshot"])
    for label, path in ([] if n in GLASS or n in REAL_ONLY else [("Native · light", f"{SNAP}/iOS26/native/test_{native_snap}.light.png"),
                        ("Native · dark", f"{SNAP}/iOS26/native/test_{native_snap}.dark.png"),
                        ("Native · accessibility", f"{SNAP}/iOS26/native/test_{native_snap}.accessibility.png"),
                        ("Zuper (default) · light", f"{SNAP}/iOS26/zuper/test_{c['snapshot']}.light.png")]):
        shots.append(f'<div class="shot"><img src="{path}" alt="{esc(n)} {esc(label)}" loading="lazy">{esc(label)}</div>')
    for snap, label in c.get("more_snapshots", []):
        for mode in ("light", "dark"):
            shots.append(f'<div class="shot"><img src="{SNAP}/iOS26/native/test_{snap}.{mode}.png" alt="{esc(n)} {esc(label)}" loading="lazy">Native · {esc(label)} · {mode}</div>')
        shots.append(f'<div class="shot"><img src="{SNAP}/iOS26/zuper/test_{snap}.light.png" alt="{esc(n)} {esc(label)}" loading="lazy">Zuper (default) · {esc(label)}</div>')
    if c.get("extra"):
        shots.append(f'<div class="shot"><img src="{SNAP}/iOS26/native/test_{c["extra"]}.light.png" loading="lazy">Native · new in 4.0.0</div>')
    real = ""
    if n in AUDIT:
        pairs = "".join(f'<div class="pair"><img src="../images/audit/{AUDIT[n]}-{o}-{m}.jpg" alt="{esc(t)}" loading="lazy">{esc(t)}: Apple (left) · Zuper .native (right)</div>'
                        for o, m, t in AUDIT_SETS if (SITE / f"images/audit/{AUDIT[n]}-{o}-{m}.jpg").exists())
        real = f"""<h2>Compared with Apple</h2><p>The same screen built with Apple's SwiftUI controls (left) and with Zuper
<code>.native</code> (right), on the simulators. Row heights, insets, separators, corner radii and text styles were measured
from these and match within 1 pt on iOS 26 and 27 (see <a href="../layout.html">Layout and metrics</a>).</p><div class="pairs">{pairs}</div>"""
        if c.get("apple_images"):
            real += "".join(f'<div class="pair"><img src="../{src}" alt="{esc(t)}" loading="lazy">{esc(t)}</div>' for src, t in c["apple_images"])
    elif c.get("apple_images"):
        pairs = "".join(f'<div class="pair"><img src="../{src}" alt="{esc(t)}" loading="lazy">{esc(t)}</div>' for src, t in c["apple_images"])
        real = f"""<h2>Compared with Apple</h2>{pairs}"""
    elif n in MAESTRO and n not in GLASS:
        imgs = "".join(f'<div class="shot"><img src="../images/maestro/{p.name}" loading="lazy">{esc(p.stem.split("-", 1)[1].replace("-", " · "))}</div>'
                       for p in sorted((SITE / "images/maestro").glob(f"{n}-*.png")))
        real = f"""<h3>On a real device</h3><p>Liquid Glass and system controls only render on a real screen. These are from
the Gallery app on the iOS 26.5 simulator (Maestro).</p><div class="shots">{imgs}</div>"""
    if n in REAL_ONLY:
        appearance = """<p class="note">This control is drawn by UIKit, which the off-screen snapshot gallery cannot render faithfully
(the switch knob would be missing), so this page shows real simulator captures only, under Compared with Apple. Since 4.0.0 it is
Apple's switch in both variants.</p>"""
    else:
        appearance = f"""<h2>Appearance</h2>
<p>Each component's own preview states (<code>{esc(c['snapshot'])}Previews.snapshot</code>) on iOS 26.5, from the snapshot gallery.
The Zuper default is proved pixel-identical to 3.0.13 by the snapshot test unless the release notes list a change.</p>
<div class="shots">{''.join(shots)}</div>"""
    li = lambda xs: "".join(f"<li>{esc(x)}</li>" for x in xs)
    m = META["components"].get(n, {})
    rows = lambda xs: "".join(f"<tr><td>{esc(k)}</td><td>{esc(v)}</td></tr>" for k, v in xs)
    status = m.get("status", "Stable")
    hero = ""
    if n in AUDIT and (SITE / f"images/audit/{AUDIT[n]}-iOS27-light.jpg").exists():
        hero = f'<figure class="hero"><img src="../{hero_image(n)}" alt="{esc(n)} next to Apple\'s control"></figure><p class="caption">iOS 27 · Apple\'s control (left) and Zuper <code>.native</code> (right).</p>'
    specs = f'<h2>Specifications</h2><table><tr><th>Property</th><th>Native variant</th></tr>{rows(m["specs"])}</table>' if m.get("specs") else ""
    vo = f'<h3>What VoiceOver says</h3><table><tr><th>Element</th><th>Spoken</th></tr>{rows(m["voiceover"])}</table>' if m.get("voiceover") else ""
    related = "".join(f'<a class="card" href="{r}.html"><b>{esc(r)}</b><span>{esc(next((x["summary"] for x in COMPONENTS if x["name"] == r), ""))}</span></a>' for r in m.get("related", []))
    changes = m.get("changelog", [])
    return page(n, f"""
<p class="eyebrow">{esc(c['group'])}</p>
<h1>{esc(n)}</h1><p class="lede">{esc(c['summary'])}</p>
<span class="status {status}">{status}</span><span class="status">Review {esc(m.get('reviewed', '—'))}</span>
{hero}
<dl class="facts"><div><dt>Apple equivalent</dt><dd>{esc(c['apple'])}</dd></div>
<div><dt>Matches Apple</dt><dd>{esc(m.get('parity', '—'))}</dd></div>
<div><dt>Used in the app</dt><dd>{esc(m.get('uses', '—'))}</dd></div></dl>
<h2>Best practices</h2>
<p>{esc(c['native'])}</p>
<ul>{li(c['use'])}</ul>
<div class="dd"><div class="do"><h4>Do</h4><ul>{li(c['do'])}</ul></div><div class="dont"><h4>Don't</h4><ul>{li(c['dont'])}</ul></div></div>
<h3>When to use Apple's control instead</h3><p>{esc(c['apple_direct'])}</p>
{specs}
{('<h3>Row kinds</h3><div class="pair"><img src="../' + c['figure'][0] + '" alt="' + esc(c['figure'][1]) + '">' + esc(c['figure'][1]) + '</div>') if c.get('figure') else ''}
<h2>Developer usage</h2>
<pre><code>{esc(c['code'])}

// Native: set once on any container; every Zuper component inside follows it.
SomeScreen()
    .zuperVariant(.native)</code></pre>
{appearance}
{real}
<h2>Accessibility</h2><p>{esc(c['a11y'])}</p>{vo}
<h2>Platform considerations</h2><p>Built for iOS 26 and 27, where the native variant matches Apple pixel for pixel (decision P1).
On iOS 17 and 18 it uses those systems' own metrics (44 pt rows, 10 pt corners, uppercase headers); small differences there are accepted.</p>
{('<h2>Related</h2><div class="grid">' + related + '</div>') if related else ''}
<h2>Change log</h2>{('<table><tr><th>Version</th><th>Change</th></tr>' + ''.join(f"<tr><td>{esc(x.split(':', 1)[0])}</td><td>{esc(x.split(':', 1)[1].strip())}</td></tr>" for x in changes) + '</table>') if changes else '<p>No changes since 4.0.0.</p>'}
""", n, depth=1)


GUIDE = {}
PAGES = [("index", "Introduction"), ("getting-started", "Getting started"), ("variants", "Variants"),
         ("typography", "Typography"), ("color", "Color"), ("color-comparison", "Colour comparison"), ("layout", "Layout and metrics"),
         ("liquid-glass", "Liquid Glass"), ("accessibility", "Accessibility"), ("testing", "Testing"),
         ("contributing", "Adding or changing a component"), ("decisions", "Decisions"), ("release-notes", "Release notes")]

def thumb(c):
    """Index card picture, like the HIG's per-component art: the top of the real iOS 27 screen (Zuper .native side of the
    audit pair) or, without an audit page, the top of the native snapshot. Written to images/thumbs/."""
    from PIL import Image
    out = SITE / "images/thumbs" / f"{c['name']}.jpg"
    out.parent.mkdir(parents=True, exist_ok=True)
    audit = SITE / f"images/audit/{AUDIT.get(c['name'], '-')}-iOS27-light.jpg"
    if AUDIT.get(c["name"]) == "Controls":  # that page opens with buttons, not the component
        audit = SITE / "-"
    if AUDIT.get(c['name']) == "Controls":  # that page opens with buttons, not the component
        audit = SITE / "-"
    if audit.exists():
        im = Image.open(audit).convert("RGB")
        w, h = im.size
        im = im.crop((w // 2 + 10, 46, w - 2, 46 + int((w // 2 - 12) / 1.5)))  # right phone, below the status bar
    else:
        src = ROOT / f"Tests/SnapshotTests/__Snapshots__/iOS26/native/test_{c.get('native_snapshot', c['snapshot'])}.light.png"
        im = Image.open(src).convert("RGB")
        w, _ = im.size
        im = im.crop((0, 0, w, int(w / 1.5)))
    # Start the window at the first content (alerts, toasts and empty states sit lower on a plain background).
    from PIL import ImageChops
    w, h = im.size if not audit.exists() else Image.open(audit).size
    full = Image.open(audit).convert("RGB").crop((w // 2 + 10, 46, w - 2, h)) if audit.exists() else Image.open(src).convert("RGB")
    bg = Image.new("RGB", full.size, full.getpixel((2, full.size[1] - 3)))
    box = ImageChops.difference(full, bg).convert("L").point(lambda v: 255 if v > 24 else 0).getbbox()
    fw, fh = full.size
    win = int(fw / 1.5)
    top = 0 if not box else max(0, min(box[1] - 16, fh - win))
    im = full.crop((0, top, fw, min(fh, top + win)))
    im.thumbnail((480, 320))
    im.save(out, quality=88)
    return f'<div class="thumb"><img src="images/thumbs/{c["name"]}.jpg" alt="" loading="lazy"></div>'


cards = lambda g: "".join(f'<a class="card" href="components/{c["name"]}.html">{thumb(c)}<b>{esc(c["name"])}</b><span>{esc(c["summary"])}</span></a>'
                          for c in COMPONENTS if c["group"] == g)
GUIDE["index"] = f"""<h1>Zuper Design System</h1>
<p class="lede">One set of components for the Zuper iOS app that looks like Zuper today and like iOS itself when you ask it to.</p>
<p>Every component has two variants. <b>Zuper</b> is the default and is unchanged from 3.0.13, so existing screens never move.
<b>Native</b> renders with Apple's own controls, text styles, semantic colours and metrics, and Liquid Glass where Apple uses
it, following the iOS 26 / 27 Human Interface Guidelines. Each native component was compared side by side with Apple's own
control on iOS 27.2, 26.5 and 17.5 and matches it within 1 pt. A screen opts in with one line.</p>
<h2>Principles</h2>
<h3>Native first</h3><p>Where Apple has a control, the native variant uses it: <code>Toggle</code>, <code>Picker</code>,
<code>DisclosureGroup</code>, <code>LabeledContent</code>, <code>ProgressView</code>, <code>ContentUnavailableView</code>,
the bordered button styles, the system alert layout. Where Apple has none (badges, toasts, timelines), the layout stays and everything else (fonts,
colours, metrics) comes from the system.</p>
<h3>Zuper is still the single entry point</h3><p>Screens use <code>Zuper.*</code> components, not raw SwiftUI controls, so a change
in one place reaches every screen and the app keeps one vocabulary (CLAUDE.md rule 8). The native look is a variant of the
component, not a fork of it.</p>
<h3>No drift</h3><p>The native variant reads only system values: text styles, <code>.label</code>, <code>.separator</code>,
system fills, system controls. When Apple changes iOS (as iOS 26 did with section headers and glass), native screens follow
without a code change. Where SwiftUI has no API (list row height and insets, section radius, alert size), the values are
measured from Apple's own controls per iOS version, kept in <code>NativeMetrics</code> and listed under
<a href="layout.html">Layout and metrics</a>.</p>
<h3>Opt in, screen by screen</h3><p>Nothing changes until a screen sets <code>.zuperVariant(.native)</code>. Move a screen behind
a feature flag, ship, then move the next.</p>
<h2>Components</h2>
{''.join(f'<h3>{g}</h3><div class="grid">{cards(g)}</div>' for g in GROUPS)}"""

GUIDE["getting-started"] = """<h1>Getting started</h1><p class="lede">Turn a screen native in one line.</p>
<h2>Add the package</h2><p>Depend on <code>zuper-swiftui</code> <code>from: "{VERSION}"</code>. 4.0.0 added the native variant; the
default <code>.zuper</code> look is unchanged. It is a major version because unused link APIs were removed; see
<a href="release-notes.html">Release notes</a>.</p>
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
<h2>Where to apply it</h2>
<p>It is a normal SwiftUI modifier: it applies to the view you attach it to and everything inside.</p>
<table><tr><th>Attached to</th><th>What becomes native</th><th>Use it for</th></tr>
<tr><td>One component: <code>Separator().zuperVariant(.native)</code></td><td>Only that component</td><td>Trying one component; a self-contained element (Dialog, EmptyState)</td></tr>
<tr><td>A card: <code>Card { … }.zuperVariant(.native)</code></td><td>The card and its rows</td><td>One section of a screen (e.g. custom fields)</td></tr>
<tr><td>A screen's root view</td><td>The whole screen</td><td>The normal case: one screen at a time, behind a flag</td></tr></table>
<p>Keep neighbours in the same variant: a native separator between Zuper rows looks unfinished. Sheets and pushed screens: set it on
their root too. Inside a native screen, <code>.zuperVariant(.zuper)</code> keeps one part in the old look (the innermost value wins).</p>
<h2>Later: native by default</h2>
<p>Once most screens are native, one line makes it the default (<code>@Entry var zuperVariant: ZuperVariant = .native</code>, a major
version). Screens that still need the old look set <code>.zuperVariant(.zuper)</code>; when none do, the Zuper code paths and the
variant are removed (follow-up F17).</p>
<div class="note">The <code>.zuper</code> body is never touched by native work. Where a component needed different modifiers
(Alert, Dialog, InputField, TileGroup), the Zuper path keeps the exact 3.0.13 modifiers in a small private
<code>ViewModifier</code>, and the snapshot test proves the pixels did not move.</div>"""

GUIDE["typography"] = """<p class="eyebrow">Foundations</p><h1>Typography</h1>
<p class="lede">One family, SF Pro, through Apple's text styles, so every word follows the user's text size, from extra small to the largest accessibility sizes.</p>
<figure class="hero"><img src="images/audit/Text-iOS27-light.jpg" alt="Apple text styles next to Zuper Text"></figure>
<p class="caption">iOS 27 · every text style drawn by Apple's <code>Text</code> (left) and Zuper <code>Text</code> in <code>.native</code> (right): pixel-identical (review 1/33).</p>

<h2>Text styles</h2>
<p>Zuper's <code>TextSize</code> is Apple's text styles one to one. Sizes below are at the default text size (Large); each grows with Dynamic Type.
Never set a point size.</p>
<table><tr><th>TextSize</th><th>Size / line</th><th>Weight</th><th>Use</th></tr>
<tr><td>.largeTitle</td><td>34 / 41 pt</td><td>regular (bold as a title)</td><td>Screen title</td></tr>
<tr><td>.title</td><td>28 / 34 pt</td><td>regular (bold as a title)</td><td>Large section or hero title</td></tr>
<tr><td>.title2</td><td>22 / 28 pt</td><td>regular (bold as a title)</td><td>Section title, empty-state title</td></tr>
<tr><td>.title3</td><td>20 / 25 pt</td><td>regular (semibold as a title)</td><td>Group title</td></tr>
<tr><td>.headline</td><td>17 / 22 pt</td><td>semibold</td><td>Card header (iOS 26 / 27), alert and dialog titles</td></tr>
<tr><td>.body</td><td>17 / 22 pt</td><td>regular</td><td>Row titles, values, field text, buttons, toasts</td></tr>
<tr><td>.callout</td><td>16 / 21 pt</td><td>regular</td><td>Emphasised secondary text</td></tr>
<tr><td>.subheadline</td><td>15 / 20 pt</td><td>regular</td><td>Zuper <code>Text</code> default; row descriptions, field labels above a value, alert and dialog messages, small buttons</td></tr>
<tr><td>.footnote</td><td>13 / 18 pt</td><td>regular</td><td>Card footer and form messages; card header on iOS 17 (uppercase)</td></tr>
<tr><td>.caption / .caption2</td><td>12 / 16 · 11 / 13 pt</td><td>regular</td><td>Metadata, timestamps</td></tr></table>

<h2>Best practices</h2>
<div class="dd"><div class="do"><h4>Do</h4><ul>
<li>Always pass <code>size:</code>. Zuper's default is <code>.subheadline</code>, not Apple's <code>.body</code>, so a row title written without it comes out too small.</li>
<li>Make titles headings: <code>Text("Jobs", size: .title2, weight: .bold).accessibilityAddTraits(.isHeader)</code>.</li>
<li>Use <code>ZText</code> only for text with a coloured part: a red required asterisk, a highlighted name.</li>
<li>Write sentence case; let text wrap.</li></ul></div>
<div class="dont"><h4>Don't</h4><ul>
<li>Don't use <code>.font(.system(size:))</code> or <code>.custom(size)</code> in native screens: they ignore the user's text size.</li>
<li>Don't add <code>.font</code> or <code>.foregroundColor</code> to a Zuper <code>Text</code>: they are ignored. Pass <code>size:</code>, <code>weight:</code>, <code>color:</code>.</li>
<li>Don't use <code>Heading</code>: deprecated in 4.0.0 (D1).</li>
<li>Don't uppercase text yourself: the native Card does it only where iOS does (iOS 17 headers).</li></ul></div></div>

<h2>Text in components</h2>
<table><tr><th>Component</th><th>Text styles (native)</th></tr>
<tr><td>Card</td><td>header .headline secondary as written (26 / 27), uppercase .footnote (17); footer .footnote secondary</td></tr>
<tr><td>ListChoice</td><td>title .body; description .subheadline secondary</td></tr>
<tr><td>KeyValue</td><td>label .subheadline secondary above a .body value (Contacts); side by side at .body</td></tr>
<tr><td>InputField / DropDown</td><td>label and value .body; message .footnote in the card footer</td></tr>
<tr><td>Button</td><td>.body; small buttons .subheadline</td></tr>
<tr><td>Alert</td><td>title .headline; message .subheadline secondary</td></tr>
<tr><td>Dialog</td><td>title .headline; message .subheadline secondary</td></tr>
<tr><td>Toast</td><td>.body semibold</td></tr>
<tr><td>EmptyState</td><td>ContentUnavailableView's own title and description</td></tr></table>

<h2>Accessibility sizes</h2>
<p>Every style grows with Dynamic Type. Row margins grow at about a third of the text rate, as Apple's do; rows that put a label beside a value
stack them at accessibility sizes (KeyValue, InputField, DropDown, ListChoice). Check every new screen at accessibility XL.</p>

<h2>The Zuper variant</h2>
<p>The default <code>.zuper</code> look keeps Zuper's fixed sizes, scaled by its own ratio table, so existing screens do not move.</p>
"""

GUIDE["color"] = """<p class="eyebrow">Foundations</p><h1>Color</h1>
<p class="lede">Colour carries meaning, never decoration. Three accent roles, everything else semantic, every value adapting to dark mode and Increase Contrast.</p>

<h2>Accent roles</h2>
<div class="swatches">
<div class="sw"><span style="background:#000"></span><span style="background:#fff;border:1px solid var(--line)"></span><b>Brand · Product Normal</b><small>black · white in dark</small><p>Buttons only (B1): filled and bordered. Labels on a brand fill use the opposite colour.</p></div>
<div class="sw"><span style="background:#0088FF"></span><span style="background:#0091FF"></span><b>System Blue</b><small>#0088FF · #0091FF (iOS 27)</small><p>Tappable text and selection (C2, N5, N6): links, phone and email values, action rows, checkmarks, Checkbox, Radio, the cursor.</p></div>
<div class="sw"><span style="background:#34C759"></span><span style="background:#30D158"></span><b>System Green</b><small>#34C759 · #30D158</small><p>The Switch when on, in both variants (S1).</p></div>
</div>
<p class="note">The app's root tint is Product Normal, so anything that just follows the tint turns black. Set blue explicitly for tappable text:
<code>ButtonLink</code> <code>.primary</code> and the selection controls already do; in your own views use <code>Color(.systemBlue)</code> or <code>.tint(nil)</code>.</p>

<h2>Semantic colours</h2>
<p>Use these by name in code, never as hex: they adapt to dark mode, Increase Contrast and future iOS versions. Values are light · dark, for reference.</p>
<table><tr><th>Role</th><th>Native</th><th>Light · dark</th><th>Zuper token</th></tr>
<tr><td colspan="4"><small>Since 4.0.0 each Zuper token below <b>is</b> this native colour (decisions C3, C4), except Cloud and the status Light tints, which keep their 3.0.13 values for the default look (C5, 4.0.4); secondary text is the secondary label colour at 75 %.</small></td></tr>
<tr><td>Primary text</td><td>.label</td><td><i class="c" style="background:#000"></i> #000 · <i class="c" style="background:#fff"></i> #FFF</td><td>inkDark</td></tr>
<tr><td>Secondary text</td><td>.secondaryLabel at 75 %</td><td>5.2:1 on the card · 8.6:1 in dark</td><td>inkNormal, inkLight, iconSecondary</td></tr>
<tr><td>Tertiary text, placeholders, chevrons</td><td>.tertiaryLabel</td><td>30 % · 30 %</td><td>(placeholders, chevrons only)</td></tr>
<tr><td>Lines</td><td>.separator (hairline)</td><td>29 % grey · 60 % grey</td><td>native only; default look: cloudNormal (3.0.13, C5)</td></tr>
<tr><td>Screen</td><td>.systemGroupedBackground</td><td><i class="c" style="background:#F2F2F7"></i> #F2F2F7 · <i class="c" style="background:#000"></i> #000</td><td>screen</td></tr>
<tr><td>Card and row surface</td><td>.secondarySystemGroupedBackground</td><td><i class="c" style="background:#fff"></i> #FFF · <i class="c" style="background:#1C1C1E"></i> #1C1C1E</td><td>whiteNormal (mapped)</td></tr>
<tr><td>Inline message (Alert)</td><td>.secondarySystemBackground</td><td>#F2F2F7 · #1C1C1E, with a 1 pt rim (N8)</td><td>status tints</td></tr>
<tr><td>Error, destructive, required asterisk</td><td>.systemRed</td><td><i class="c" style="background:#FF3B30"></i> #FF3B30 · <i class="c" style="background:#FF453A"></i> #FF453A</td><td>redNormal</td></tr>
<tr><td>Loading placeholder (Skeleton)</td><td>label at 16 %</td><td>214 on white · 64 on the dark card (review 33)</td><td>cloud tokens</td></tr>
<tr><td>Alert / Dialog panels, Toast</td><td>Liquid Glass (iOS 26 / 27), material (17)</td><td>takes the colour of what is behind</td><td>—</td></tr></table>

<h2>Status colours</h2>
<p>Since 4.0.0 the Zuper status tokens are these system colours in <b>both</b> variants (decision C3): <code>.blueNormal</code> is
<code>.systemBlue</code>, <code>.blueDark</code> its readable text shade, <code>.blueLight</code> its 15 % tint, and the same for green, orange, red and indico.
White text on a status fill uses the deeper fill (<code>Status.nativeSolidFillColor</code>). On iOS 27 system blue is <code>#0088FF</code>.</p>
<p>Info, success, warning and critical use <code>.systemBlue</code>, <code>.systemGreen</code>, <code>.systemOrange</code> and <code>.systemRed</code>. Text in a
status colour (badges, Alert with <code>applyStatusColor</code>) is shaded until it reads at <b>4.5:1 or more</b> in light and dark (A1,
<code>Status.nativeTintedTextColor</code>, tested by <code>BadgeContrastTests</code>). Never show a status by colour alone: keep the icon or the word.</p>

<h2>Best practices</h2>
<div class="dd"><div class="do"><h4>Do</h4><ul>
<li>Use the brand colour for buttons, blue for tappable text and selection, green for the Switch.</li>
<li>Name colours semantically (<code>.label</code>, <code>.secondaryLabel</code>, <code>.separator</code>).</li>
<li>Check every screen in dark mode and with Increase Contrast.</li></ul></div>
<div class="dont"><h4>Don't</h4><ul>
<li>Don't make text blue unless it is tappable.</li>
<li>Don't add a blue (<code>.accent</code>) button style: buttons use the brand colour (B1).</li>
<li>Don't put hex or RGB colours in a view.</li></ul></div></div>
<p class="note">Explicit colours you pass (<code>.custom(…)</code>, a Separator colour, a ButtonLink custom style) are kept; Zuper tokens passed to
native components are mapped to the system colour for their role. In 3.0.13 Zuper's Ink Normal was <code>#F5F5F5</code> in dark mode, almost no contrast
with primary text; the native variant fixes this.</p>
"""

def color_comparison():
    """Every Zuper colour token: its 3.0.13 value, what it is now, and the native colour for its role (Docs/guide/colors.json)."""
    data = json.loads((ROOT / "Docs/guide/colors.json").read_text())
    hexs = lambda c: "#%02X%02X%02X" % tuple(c[:3]) + ("" if c[3] >= 0.999 else f" · {round(c[3] * 100)} %")
    css = lambda c: f"rgba({c[0]},{c[1]},{c[2]},{c[3]})"
    def sw(c, mode):
        if not c:
            return '<td class="cc-none">no system colour</td>'
        return f'<td><div class="cc-tile {mode}"><span style="background:{css(c)}"></span></div><small>{hexs(c)}</small></td>'
    label = {"native": ('cc-same', '= native'), "adjusted": ('cc-close', 'native, adjusted'), "brand": ('cc-brand', 'brand')}
    names = {"blueText": "systemBlue, text shade (A1)", "greenText": "systemGreen, text shade (A1)", "orangeText": "systemOrange, text shade (A1)",
             "redText": "systemRed, text shade (A1)"}
    fams = []
    for fam in ["Ink", "Icon", "Cloud", "White", "Screen", "Product", "Blue", "Green", "Orange", "Red", "Indico"]:
        rows = [r for r in data["rows"] if r["family"] == fam]
        def tr(r):
            con = r["contrast"]
            ctext = "<br>".join(f"{m}: {con[m][0]} → {con[m][1]}" for m in ("light", "dark") if m in con) or "—"
            native = names.get(r["native"], (r["native"] or "—").replace("@15", " at 15 %"))
            cls, word = label[r["status"]]
            return (f'<tr><td><b>{esc(r["token"])}</b><br><small>{r["kind"]}</small></td>'
                    f'{sw(r["zuper"]["light"], "light")}{sw(r["now"]["light"], "light")}{sw(r["sys"].get("light"), "light")}'
                    f'{sw(r["zuper"]["dark"], "dark")}{sw(r["now"]["dark"], "dark")}{sw(r["sys"].get("dark"), "dark")}'
                    f'<td><code>{esc(native)}</code></td><td><span class="{cls}">{word}</span></td><td><small>{ctext}</small></td></tr>')
        head = ('<tr><th>Token</th><th>3.0.13<br>light</th><th>Now<br>light</th><th>Native<br>light</th>'
                '<th>3.0.13<br>dark</th><th>Now<br>dark</th><th>Native<br>dark</th><th>Native colour</th><th>Now is</th>'
                '<th>Text contrast<br>3.0.13 → now</th></tr>')
        base = "".join(tr(r) for r in rows if not r["state"])
        states = [r for r in rows if r["state"]]
        more = (f'<details><summary>Hover and active states ({len(states)})</summary><table class="cc">{head}{"".join(tr(r) for r in states)}</table></details>'
                if states else "")
        fams.append(f'<h2>{fam}</h2><table class="cc">{head}{base}</table>{more}')
    counts = {k: sum(1 for r in data["rows"] if r["status"] == k) for k in ("native", "adjusted", "brand")}
    return f"""<p class="eyebrow">Foundations</p><h1>Colour comparison</h1>
<p class="lede">Every Zuper colour token in 3.0.13, what it is now ({VERSION}), and the native iOS colour for its role, in light and dark.</p>
<div class="facts"><div><dt>= native</dt><dd>{counts['native']} tokens are now exactly the iOS colour</dd></div>
<div><dt>Native, adjusted</dt><dd>{counts['adjusted']} use the iOS colour, tuned on purpose (75 % grey for readable secondary text, readable text shades, pressed steps)</dd></div>
<div><dt>Brand</dt><dd>{counts['brand']} Product tokens stay Zuper's brand</dd></div></div>
<p>Decisions C3 (status: Blue, Green, Orange, Red, Indico) and C4 (neutrals: Ink, Icon, Cloud, White, Screen) moved the tokens to iOS's colours;
Product is unchanged. <b>4.0.4 (C5):</b> Cloud and the status Light tints are back to their 3.0.13 values, because on iOS 26 / 17 the system greys made 1 pt
lines three times heavier than Apple's hairline and the 15 % tints turned yellow warnings orange (audit IOS-5119). Values were resolved by iOS itself on the iOS 27.2 simulator (<code>ColorDumpTests</code>,
<code>scripts/color-compare.py</code>). Swatches sit on the card colour (white in light, #1C1C1E in dark); colours with transparency are shown as iOS draws them
there. <b>Text contrast</b> is against the card (4.5:1 is the WCAG AA minimum for body text). Status tints are the system colour at 15 % over the card.</p>
<div class="note">Why some are adjusted rather than exact: Apple's secondary grey (60 %) reads at 3.4:1 on white, below 4.5:1 for small text, so Ink
Normal, Ink Light and Icon Secondary use it at 75 % (5.2:1). Status <b>Dark</b> tokens are the system hue shaded until text reads at 4.5:1 on its tint (A1).
Hover and active are darker steps of the system colour. iOS 27's system blue is <code>#0088FF</code> (older iOS: #007AFF).</div>
{"".join(fams)}"""


GUIDE["color-comparison"] = color_comparison()
GUIDE["layout"] = """<h1>Layout and metrics</h1><p class="lede">System metrics, measured where SwiftUI has no API.</p>
<p>Zuper rows live in a <code>ScrollView</code> of <code>Card</code>s, not in a <code>List</code>, so the list metrics are not
applied for free. They were measured from Apple's <code>List(.insetGrouped)</code>, <code>Form</code> and <code>.alert</code> on the
simulators and are kept in <code>NativeMetrics</code>, chosen by the running iOS version.</p>
<table><tr><th>Metric</th><th>iOS 17.5</th><th>iOS 26.5</th><th>iOS 27.2</th><th>API</th></tr>
<tr><td>Row height (one line of .body)</td><td>44 pt</td><td>56 pt</td><td>52 pt</td><td><code>rowMinHeight</code></td></tr>
<tr><td>Row text inset in a section</td><td>20 pt</td><td>16 pt</td><td>20 pt</td><td><code>rowInset</code></td></tr>
<tr><td>Row vertical margin</td><td colspan="3">11 pt, growing at a third of the Dynamic Type rate</td><td><code>rowVerticalPadding</code></td></tr>
<tr><td>Section side margin</td><td>20 pt</td><td>16 pt</td><td>16 pt</td><td><code>sectionMargin</code></td></tr>
<tr><td>Space between sections</td><td colspan="3">35 pt</td><td><code>sectionSpacing</code></td></tr>
<tr><td>Row separator</td><td>1 px</td><td>1 pt</td><td>1 pt</td><td><code>separatorThickness</code> (colour <code>.separator</code>); takes no layout height, drawn into the row above</td></tr>
<tr><td>Section corner radius</td><td>10 pt</td><td>24 pt</td><td>24 pt</td><td><code>sectionCornerRadius</code></td></tr>
<tr><td>Section header</td><td>footnote, uppercase</td><td colspan="2">.headline, as written</td><td>Card(header:)</td></tr>
<tr><td>Header → card / card → footer</td><td>6 / 8 pt</td><td>10 / 10 pt</td><td>10 / 8 pt</td><td><code>sectionHeaderSpacing</code>, <code>sectionFooterSpacing</code></td></tr>
<tr><td>Header / footer inside the section gap</td><td>0.3 / 5.4 pt</td><td colspan="2">7.6 / 11.4 pt</td><td><code>sectionHeaderOverlap</code>, <code>sectionFooterOverlap</code></td></tr>
<tr><td>Free content inset (vertical)</td><td>13 pt</td><td colspan="2">15 pt</td><td><code>freeContentVerticalInset</code></td></tr>
<tr><td>Field row (label above value): label→value / extra vertical</td><td>4 / 2 pt</td><td colspan="2">0 / 3.5 pt</td><td><code>fieldLabelSpacing</code>, <code>fieldExtraVerticalPadding</code></td></tr>
<tr><td>DisclosureGroup child indent</td><td colspan="3">20 pt</td><td><code>disclosureIndent</code></td></tr>
<tr><td>Alert width / radius</td><td>270 pt / 14 pt</td><td>320 pt / ~35 pt</td><td>320 pt / ~38 pt</td><td>Dialog</td></tr></table>
<h3>Building a screen</h3>
<pre><code>ScrollView {
    VStack(spacing: NativeMetrics.sectionSpacing) {
        Card(contentLayout: .fill, style: .grouped) {
            ListChoice("General", action: openGeneral)             // system row, no padding needed
            KeyValue("Version", value: "26.5", layout: .horizontal)
                .zuperRowPadding()                                 // custom row: system insets and height
        }
    }
    .padding(.horizontal, NativeMetrics.sectionMargin)
}
.background(Color(uiColor: .systemGroupedBackground))
.zuperVariant(.native)</code></pre>
<h3>Segmented control</h3>
<p>Use SwiftUI's own control (Tabs was removed in 4.0.0). The default segment is the selection's starting value.</p>
<pre><code>@State private var tab = 0            // default: first segment

Picker("Section", selection: $tab) {
    Text("Details").tag(0)
    Text("Line items").tag(1)
    Text("Activity").tag(2)
}
.pickerStyle(.segmented)
.labelsHidden()</code></pre>
<p>2 to 5 short labels; it switches views in place (for different screens use a tab bar or navigation).</p>
<ul><li>Tap targets at least 44 × 44 pt.</li><li>Row separators start where the text starts.</li>
<li>Spacing tokens (<code>.small</code>, <code>.medium</code>…) are unchanged in both variants.</li>
<li>Re-measure on every new iOS: <code>scripts/audit-capture.sh &lt;sim&gt;</code>, then compare the Apple and Zuper screens.</li></ul>"""

GUIDE["liquid-glass"] = """<h1>Liquid Glass</h1><p class="lede">For controls and navigation, never for content.</p>
<p>iOS 26 draws controls and navigation in Liquid Glass. The native variant uses it where Apple does, and nowhere else.
The HIG (Materials) says not to use Liquid Glass in the content layer, so buttons inside content are bordered, as Apple's
own content buttons are (Contacts, Settings).</p>
<table><tr><th>Component</th><th>iOS 26</th><th>Before iOS 26</th></tr>
<tr><td>Button</td><td>.borderedProminent / .bordered (content layer, no glass)</td><td>.borderedProminent / .bordered</td></tr>
<tr><td>Tabs</td><td>segmented Picker (system glass selection)</td><td>segmented Picker</td></tr>
<tr><td>Switch</td><td>Toggle (system)</td><td>Toggle</td></tr>
<tr><td>Toast, Dialog</td><td>glass surface (Dialog: the system alert panel)</td><td>.regularMaterial</td></tr>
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
variants, on iOS 27 and 26 (402 pt) and iOS 17 (375 pt). The <code>.zuper</code> images were recorded on 3.0.13 before any variant
work, so a passing run proves the default look did not change by a single pixel.</p>
<pre><code>scripts/gallery.sh                  # compare everything on iOS 27.2 + 26.5 + 17.5
scripts/gallery.sh native Collapse  # re-record .native for one component, then compare
python3 scripts/compare-sheet.py    # before | after sheets in /tmp/zsw-evidence</code></pre>
<h2>Maestro on a real simulator (glass and system controls)</h2>
<p>Off-screen snapshots cannot draw Liquid Glass or UIKit-backed controls. The Gallery app (<code>Gallery/</code>) shows any
component in either variant; Maestro screenshots it on the simulator.</p>
<pre><code>cd Gallery &amp;&amp; tuist generate --no-open &amp;&amp; cd ..
xcodebuild -project Gallery/ZuperGallery.xcodeproj -scheme ZuperGallery \\
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' -derivedDataPath $HOME/Library/Caches/zsw-gallery build
scripts/maestro-capture.sh &lt;sim-udid&gt; native light Button Switch Tabs
python3 scripts/maestro-sheet.py Button Switch Tabs</code></pre>
<h2>Apple audit (native vs the real Apple control)</h2>
<p>The Gallery app's audit pages build the same screen twice: with Apple's SwiftUI controls and with Zuper <code>.native</code>.
Capture both on every OS, then compare (the guide's "Compared with Apple" images come from here).</p>
<pre><code>scripts/audit-capture.sh &lt;sim-udid&gt; [List Form Disclosure Controls Text Empty Alert]
python3 scripts/audit-export.py     # Apple | Zuper pairs into Docs/site/images/audit</code></pre>"""

GUIDE["testing"] += """
<h2>Verification status</h2>
<p>What "matches Apple" means so far, per check. Updated after each component review. Parity target is iOS 26 and 27 (decision P1); on iOS 17 and 18 small differences are accepted.</p>
<table><tr><th>Status</th><th>What</th></tr>
<tr><td>Identical</td><td>ButtonLink (text buttons, with the app's black tint); Buttons, every style and size (pixel-identical, light, dark, accessibility); Text styles (also dark and accessibility); Separator line (light, dark); icons beside text (3 text sizes);
KeyValue field rows vs Contacts; ListChoice chevron and description rows and checkmarks (iOS 26 / 27); action-row blue.</td></tr>
<tr><td>Within 1 pt</td><td>List, Rows, Form and Sections pages on iOS 27 / 26 / 17: every row height, separator position and gap between sections (most identical; iOS 17 form rows +0.6 pt). InputField pixel-diffed on 27 / 26: light and dark identical except sub-pixel edges; accessibility sizes within 0.7 pt. iOS 17 accessibility differs on purpose (Apple's Form truncates on one line; ours stacks).</td></tr>
<tr><td>Known difference</td><td>First card with a header at the top of a screen sits 17.4 pt lower than a List's first section (screen spacing, F20); iOS 27 ListChoice add-button row 52 vs 55 pt (hand-built Apple reference).</td></tr>
<tr><td>Looked at, not measured</td><td>Dark and accessibility captures of the Rows, Sections and Values pages.</td></tr>
<tr><td>Snapshot environment</td><td>Snapshots run on dedicated simulators with English (US) only: a second preferred language (Hindi) made iOS 27 draw all text with taller line heights.</td></tr>
<tr><td>Not compared yet</td><td>iPad (F24); iOS 17 / 18 and iPad app screens (QA, IOS-5136). Done: whole-app audit today vs 4.0.5 default vs native, 199 screens light and 47 dark on the latest app (IOS-5136), and iPhone iOS 27 light + dark device check, 24 screens (F40, IOS-4997). Required asterisk and prefix text have no Apple equivalent: checked visually only.</td></tr>
<tr><td>Device test (F22, F23)</td><td>Every native component tested on a real iPhone by Sabari, 7 Dec 2026: all passed.</td></tr>
<tr><td>Interactions (F22)</td><td>Row press colour measured on a simulator recording: Apple's list highlight is <code>systemGray4</code>, the same as native ListChoice. Switch, Collapse, Progress, Button, ButtonLink, EmptyState and InputField use Apple's controls (Apple's interactions). Dialog buttons darken when pressed like Apple's. Press timing and animations of the custom pieces need a device: <code>Docs/DEVICE-CHECKLIST.md</code>.</td></tr>
<tr><td>VoiceOver (F23)</td><td><code>VoiceOverDumpTests</code> reads what VoiceOver announces for each native component and for Apple's controls: Collapse, Switch and Progress are identical to Apple's; rows, headers, DropDown, Checkbox, Radio, Alert, Dialog, Badge and KeyValue read correctly. Toasts are now announced. The text field, dialog focus and long-press Copy need a device.</td></tr>
<tr><td>App compile (F26)</td><td>The whole Zuper app (development 5a8b0ba) built against 4.0.0 (feat/native-variant bfd0b50) in an isolated checkout, 6 Dec 2026: 0 Swift errors; warnings only for the planned deprecations (Heading 17, isSelectable 30, Illustration 4, NotificationBadge 2). The final link stops on GoogleMaps' x86_64-only simulator slice, unrelated to the design system.</td></tr>
<tr><td>Approximate reference</td><td>Two Apple references were rebuilt rather than taken from Apple's screen: the pick-several list and today's custom fields view.</td></tr></table>"""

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
<li><b>Update this guide</b>: the component's entry in <code>Docs/guide/components.json</code> and its facts in <code>Docs/guide/meta.json</code> (status, specs, what VoiceOver says, change log), then <code>python3 scripts/build-docs.py</code>.</li>
</ol>"""

GUIDE["decisions"] = """<h1>Decisions</h1><p class="lede">Choices that need a human, and constants that aren't from an API.</p>
<table><tr><th>ID</th><th>Decision</th><th>Why</th><th>Status</th></tr>
<tr><td>N1</td><td>Checkbox and Radio use the iOS selection indicator (<code>checkmark.circle.fill</code> / <code>circle</code>).</td>
<td>iOS has no checkbox or radio; this is the iOS selection pattern (Reminders, Photos, Mail). Radio is used standalone in the app, so the off state stays visible.</td><td>Approved (Sabari, 2 Dec 2026)</td></tr>
<tr><td>N2</td><td>InputField / DropDown are Form rows (<code>LabeledContent</code> layout) inside a <code>Card(.grouped)</code>; messages are the section footer below the card.</td>
<td>iOS forms (Contacts, Settings, Calendar) use label-and-field rows in sections, not boxed fields.</td><td>Approved (Sabari, 2 Dec 2026)</td></tr>
<tr><td>N3</td><td>Native matches Apple everywhere, including the DropDown value in the tint colour (overrides the grey of IOS-4937) and grey alert buttons.</td>
<td>"Same as Apple" (Sabari, 2 Dec 2026).</td><td>Approved</td></tr>
<tr><td>N4</td><td>Button in content is bordered, not glass.</td><td>HIG Materials: no Liquid Glass in the content layer.</td><td>Done</td></tr>
<tr><td>M1</td><td>List metrics: section radius, row height, insets, margins, spacing, disclosure indent, alert size (see <a href="layout.html">Layout and metrics</a>).</td><td>Measured from Apple's List, Form and .alert on the 27.2 / 26.5 / 17.5 simulators; no API.</td><td>Re-measure on new iOS</td></tr>
<tr><td>M2</td><td>ListChoice / Tile press highlight <code>systemGray4</code>.</td><td>Close to a selected List row; exact shade unverified.</td><td>Unverified</td></tr>
<tr><td>M3</td><td>Switch tint system green set explicitly.</td><td>The app's global black tint would colour the switch (same as IOS-4937 D2).</td><td>Done</td></tr>
<tr><td>D1</td><td>Heading is deprecated: Text + <code>.accessibilityAddTraits(.isHeader)</code>, as SwiftUI does. Heading's body is now that Text.</td>
<td>17 app calls; Text covers every parameter; 40 / 40 renders pixel-identical (iOS 27.2, 17.5). Warning now, removal after the app migrates.</td><td>Approved (Sabari, 2 Dec 2026)</td></tr>
<tr><td>D2</td><td>ZText <code>isSelectable</code> is deprecated: copyable text is <code>Text</code> + <code>.textSelection(.enabled)</code>. ZText stays for text with a coloured part (required asterisk, highlighted name).</td>
<td>App: 45 ZText calls, 30 copy, 11 required asterisk, 3 highlight, 1 plain. Verified on iOS 27.2 / 26.5 / 17.5: Zuper Text with .textSelection behaves exactly like Apple's Text; the old Copy bubble is misplaced on 17 / 26.</td><td>Approved (Sabari, 2 Dec 2026)</td></tr>
<tr><td>D3</td><td>TextLink and every link parameter are removed; the release is 4.0.0. Links are SwiftUI <code>Text</code> with Markdown / <code>AttributedString</code>.</td>
<td>0 uses in the app; TextLink was already deprecated; removing public API is a major version. Heading and isSelectable stay deprecated (the app still uses them).</td><td>Approved (Sabari, 2 Dec 2026)</td></tr>
<tr><td>D4</td><td>Illustration is deprecated: SwiftUI <code>Image</code>. EmptyState and Dialog keep <code>imgName:</code> and draw it with Image internally.</td>
<td>Apple has no illustration control. 4 direct calls in the app; 197 indirect (EmptyState 190, Dialog 7) unchanged. Gallery pixel-identical.</td><td>Approved (Sabari, 2 Dec 2026)</td></tr>
<tr><td>N5</td><td>Native collapsible groups (custom fields V2): Edit is a long-press menu on the header plus a visible Edit button in the card, not a header pencil; Apple's 20 pt child indent is kept; only tappable values are blue (system link colour).</td>
<td>Apple's apps don't put buttons in disclosure headers; Contacts shows plain values in the text colour and links in blue.</td><td>Approved (Sabari, 3 Dec 2026)</td></tr>
<tr><td>N6</td><td>ListChoice rows: .radio and .checkbox show Apple's plain checkmark, no circle (system blue on chosen rows, nothing otherwise); standalone Checkbox / Radio keep the circle; action rows pass a blue title (titleColor: .custom(.systemBlue)), info and menu rows stay in the text colour.</td>
<td>Apple's inline Picker and List Button rows (measured exact on 27.2 / 26.5 / 17.5). Most of the app's 37 rows without a chevron are info / menu rows, so blue is opt-in.</td><td>Approved (Sabari, 3 Dec 2026)</td></tr>
<tr><td>N7</td><td>DropDown's trailing mark is Apple's affordance, never a custom arrow: <code>.chevronRight</code> = a navigation row (grey value, chevron.right, as NavigationLink); <code>.none</code> = no mark; anything else (<code>.chevronDown</code>, the app's dropdown or calendar image) = the menu picker's chevron.up.chevron.down with the value in the tint colour. A prefix icon sits before the value. The placeholder stays tertiary (Apple's Picker has none). Review 27/33.</td></tr>
<tr><td>N8</td><td>Alert (inline message) is laid out like TipKit's TipView, iOS's inline message: card colour with a soft rim, a large status icon (the status is the icon, not a tinted box), headline title, secondary message, large semibold capsule buttons with the primary last. Chosen by Sabari over the tinted box, review 29/33. <b>Replaced by N10 (4.0.5) and N13 (4.0.7)</b>: native inline messages are compact; TipView is no longer used.</td></tr>
<tr><td>N9</td><td>Toast is a Liquid Glass HUD capsule as Apple's apps show (no public API), measured against Safari's "Added to Bookmarks" HUD: centred, hugging the message, body semibold. Chosen by Sabari over the full-width bar, review 31/33. It stays at the top (where the app places it); Apple's HUD sits at the bottom above the toolbar, see F38.</td></tr>
<tr><td>N10</td><td>Inline messages (Alert) with no or one action use a compact layout: title3 status icon, headline title, secondary message and the action as text (readable red for critical, blue otherwise); TipView's layout stays for two buttons. TipView's 38 pt icon and full-width capsule made a routine error dominate Home. Evidence: audit IOS-5119 (DS-3). Approved by Sabari (option A).</td></tr>
<tr><td>N11</td><td>EmptyState is a compact block in native: image up to 88 pt, headline title, subheadline secondary message, one regular-size button in the caller's style (brand by default). ContentUnavailableView's 22 pt bold title and small button were too loud inside tabs and lists. Evidence: audit IOS-5119 (DS-4). Approved by Sabari.</td></tr>
<tr><td>N12</td><td>A destructive action next to the main button is a red text link under it (<code>ButtonLink(…, colorStyle: .destructive)</code>, the readable red: 5.7:1 light, 6.7:1 dark), not a second filled button: one strong action per view, as Apple's "Delete Contact". 4.0.7.</td></tr>
<tr><td>N13</td><td>Native Alert with two actions: small capsules in the status colour on the compact card (primary filled, secondary tinted, primary last), replacing TipView's large capsules (N8), which dominated dense screens such as Home. <code>cardColor:</code> <code>.white</code> (default) or <code>.grey</code>. 4.0.7.</td></tr>
<tr><td>C3</td><td>Status colours (Blue, Green, Orange, Red, Indico) are iOS's system colours in both variants: Normal = the system colour; Dark = the same hue shaded to 4.5:1 for text (A1); Light = 15 % tint; Hover / Active = darker steps. White text on a status fill (filled badges, status and destructive buttons) sits on the deeper A1 fill. Selection and focus (Checkbox, Radio, focus ring, help text) use blue instead of indigo. Chosen by Sabari from a before / after of a real screen; tested by BadgeContrastTests.</td></tr>
<tr><td>C4</td><td>Neutral colours (Ink, Icon, Cloud, White, Screen) are iOS's semantic colours in both variants: Ink Dark / Icon Primary = label; Ink Normal, Ink Light, Icon Secondary = the secondary label colour at 75 % (5.2:1 on the card in light mode, where Apple's 60 % is 3.4:1); Cloud = system fills and greys; White = the card colour; Screen = the grouped background. Product (brand) unchanged. Hard-coded app colours checked: none copies the old navy. Chosen by Sabari from a before / after of a real screen; tested by BadgeContrastTests.</td></tr>
<tr><td>C5</td><td>Default look keeps the 3.0.13 Cloud greys (lines, borders, grey fills) and status Light tints (yellow warning, light pink error, badge backgrounds); native draws separator hairlines, system fills and neutral message boxes. Found by the whole-app audit: Apple's opaqueSeparator is 198 on iOS 26 / 17 (231 on 27), three times heavier than Apple's hairline at Zuper's 1 pt, and the 15 % tints turned warnings orange. Blue selection, ink, white and status text / icon colours stay from 4.0. Evidence: audit IOS-5119, 160 screens per version; measured on the app: lines 238 (today) · 198 (4.0.3) · 238 (4.0.4). Approved by Sabari.</td></tr>

<tr><td>D5</td><td>Tile and TileGroup removed in 4.0.0; a tappable box is a ListChoice in a Card. <code>.tileBorder</code> stays.</td>
<td>0 uses in the app; same job as ListChoice; Apple has no tile control (a list row).</td><td>Approved (Sabari, 4 Dec 2026)</td></tr>
<tr><td>D6</td><td>HorizontalScroll removed in 4.0.0: SwiftUI <code>ScrollView(.horizontal)</code>.</td>
<td>0 uses in the app; the app already uses ScrollView(.horizontal) 96 times.</td><td>Approved (Sabari, 4 Dec 2026)</td></tr>
<tr><td>A1</td><td>Native status badges: text and solid fills shaded to 4.5:1 (WCAG AA) in light and dark; enforced by BadgeContrastTests.</td>
<td>Plain system colours on their own 15 % tint measured 1.8-2.9:1 in light mode; .zuper badges are 1.0:1 for green / orange in dark mode (unchanged in .zuper, see F28).</td><td>Done</td></tr>
<tr><td>D7</td><td>NotificationBadge deprecated: Badge draws the same count (true circle for one digit).</td>
<td>2 app calls (Messages list cards); Badge already measured 24 x 24 pt for one digit; one component for pills and counts.</td><td>Approved (Sabari, 4 Dec 2026)</td></tr>
<tr><td>D8</td><td>Tag, TagGroup, TagModel, CollectionView and isFadeIn removed in 4.0.0.</td>
<td>0 uses in the app (CollectionView and isFadeIn only served TagGroup). Apple: Toggle with .button style.</td><td>Approved (Sabari, 5 Dec 2026)</td></tr>
<tr><td>B1</td><td>Native buttons use the Zuper brand colour (Product Normal): primary black with white text, white with black text in dark mode; secondary and neutral grey with label-colour text; destructive red. Blue is only for tappable text. No extra .accent style for now (F31 if a screen needs it).</td>
<td>The app tints its root with Product Normal; .tint(nil) reset native buttons to Apple blue and screens outside the root would be blue. Same colour as today's .zuper primary.</td><td>Approved (Sabari, 5 Dec 2026)</td></tr>
<tr><td>S1</td><td>Switch is Apple's green Toggle in every variant (the blue capsule is removed), with an optional accessibilityLabel.</td>
<td>The app had already replaced Zuper Switch with its own green ZSwitch (24 uses); only 1 call still drew the blue capsule. One switch everywhere; .zuper changes on purpose.</td><td>Approved (Sabari, 5 Dec 2026)</td></tr>
<tr><td>C2</td><td>Selection indicators are system blue in every native component (Checkbox, Radio, ListChoice checkmarks), whatever the app tint.</td>
<td>The app's black root tint made checkboxes black while list checkmarks were blue; one colour for "selected".</td><td>Approved (Sabari, 5 Dec 2026)</td></tr>
<tr><td>D9</td><td>Tabs and Tab removed in 4.0.0: use SwiftUI's segmented Picker directly.</td>
<td>0 uses in the app, which already uses Picker(.segmented) 58 times; native Tabs only wrapped it.</td><td>Approved (Sabari, 5 Dec 2026)</td></tr>
<tr><td>P1</td><td>Parity target: iOS 26 and 27 (most users). On iOS 17 and 18 the native variant must work and look right, but small differences from Apple are accepted (row spacing, iOS 17's truncating Form at accessibility sizes).</td>
<td>Most users are on iOS 26 / 27; there is no iOS 18 simulator on the review Mac.</td><td>Approved (Sabari, 5 Dec 2026)</td></tr>
<tr><td>K1</td><td>KeyValue key uses <code>valueSize</code> in the Zuper variant (pre-existing); <code>keySize</code> is unused.</td>
<td>Changing it moves every Zuper KeyValue; the native variant uses its own sizes.</td><td>Follow-up</td></tr>
<tr><td>C1</td><td><code>Color.separator</code> says it maps to <code>.separator</code> but is opaque Cloud Normal (pre-existing).</td>
<td>Changing the token moves every Zuper separator; native uses the system colour.</td><td>Follow-up</td></tr>
</table>"""

GUIDE["release-notes"] = """<h1>Release notes</h1><p class="lede">The latest release is {VERSION}. 4.0.0 introduced the native variant; the
patch releases after it come from the whole-app audit (IOS-5119). Docs-only changes go to main without a new version.</p>
<h2>4.0.1 – 4.0.6</h2>
<table><tr><th>Version</th><th>Look</th><th>Change</th></tr>
<tr><td>4.1.0</td><td>API</td><td><code>Zuper.Button.ButtonStyle</code> has a public <code>init(style:size:)</code>: a <code>Menu</code> takes the
Zuper button look with <code>.menuStyle(.button).buttonStyle(Zuper.Button.ButtonStyle(style: .primary))</code> instead of a copied style (IOS-5197).
Additive; no visual change. New snapshot <code>test_Button_menu</code>.</td></tr>
<tr><td>4.0.7</td><td>Native</td><td><code>Alert</code> with two actions: small capsules on the compact card (N13); new <code>cardColor:</code>
<code>.white</code> / <code>.grey</code>. <code>Button</code>: destructive and filled status buttons use the deeper status fill and subtle ones a readable
label, so white and status text read at 4.5:1 or more (A1; Apple's bright fills gave 2.0–3.6:1). <code>ButtonLink</code> destructive text in the readable
red (N12). New snapshot <code>test_Alert_two_actions</code> and contrast test <code>test_nativeButtonsMeetWCAGAA</code>.</td></tr>
<tr><td>4.0.6</td><td>Native</td><td><code>ListChoice</code> icon tiles: the white SF Symbol fits inside 66 % of the tile, as Apple's Settings
icons; wide symbols (checklist, ruler) filled 79 % before (F41, audit DS-7). New snapshot <code>test_ListChoice_tiles</code>.</td></tr>
<tr><td>4.0.5</td><td>Native</td><td><code>Alert</code> with no or one action is compact, the action as text (N10); <code>EmptyState</code> is a
compact block with a regular-size brand button (N11); <code>Toast</code> sits at the bottom above the tab bar, subheadline regular, swipe
down to dismiss. Default look unchanged.</td></tr>
<tr><td>4.0.4</td><td>Default</td><td>Decision C5: the Cloud greys (lines, borders, grey fills) and the light-mode status Light tints (yellow
warning, light pink error, badge backgrounds, Alert borders) are back to their 3.0.13 values; 4.0.0–4.0.3 drew them darker on iOS 26 / 17.
Dark mode and pressed tints keep 4.0 for contrast. <code>TimelineLine</code> picks native colours explicitly.</td></tr>
<tr><td>4.0.3</td><td>Native</td><td><code>Skeleton</code> uses <code>secondarySystemFill</code>, lighter than <code>.redacted</code> on large blocks.</td></tr>
<tr><td>4.0.1, 4.0.2</td><td>Docs</td><td><code>DESIGN.md</code>, the skill and links to every guide page.</td></tr></table>
<h2>4.0.0</h2><p>The native variant.</p>
<h2>New</h2><ul>
<li>Every component has a native variant: <code>.zuperVariant(.native)</code> on a screen. The default <code>.zuper</code> is
pixel-identical to 3.0.13 (snapshot gallery on iOS 27.2, 26.5, 17.5).</li>
<li><code>NativeMetrics</code> (measured system list metrics) and <code>.zuperRowPadding()</code>. Separate rows in a card with
<code>Separator().padding(NativeMetrics.rowSeparatorInsets)</code>: Apple's line starts at the row text and, on iOS 26 / 27, stops the
same inset short of the trailing edge.</li>
<li><code>EmptyState(…, layout:)</code> is now optional (<code>nil</code> by default; existing calls compile unchanged). Without it, native draws the image at its own size as Apple does; <code>.zuper</code> keeps 120 pt.</li>
<li>Additive inits: <code>Card(header:footer:…)</code> (Apple section header and footer); <code>KeyValue(_:layout:value:)</code> with a view value.</li></ul>
<h2>Breaking changes</h2>
<p>None of these are used by the Zuper iOS app (checked: 0 calls; the app compiles against 4.0.0 with 0 Swift errors).</p>
<table><tr><th>Removed</th><th>Use instead</th></tr>
<tr><td><code>TextLink</code>, <code>TextLinkView</code></td><td><code>Text</code> with Markdown / <code>AttributedString</code> links and <code>.environment(\\.openURL, …)</code></td></tr>
<tr><td><code>linkColor</code> / <code>linkAction</code> on ZText, BadgeList, ListItem, Label.Style.text, FieldLabel;
<code>labelLinkColor</code> / <code>labelLinkAction</code> on FieldWrapper; Alert <code>descriptionLinkAction</code></td><td>Same as above. <code>&lt;a href&gt;</code> in ZText is drawn in the link colour but is not tappable.</td></tr>
<tr><td><code>Tile</code>, <code>TileGroup</code>, <code>TileButtonStyle</code>, <code>TileDisclosure</code>, the Tile accessibility IDs</td><td><code>ListChoice</code> in a <code>Card</code> (a tappable row). The <code>.tileBorder</code> modifier stays.</td></tr>
<tr><td><code>Tag</code>, <code>TagGroup</code>, <code>TagModel</code>, <code>CollectionView</code>, the <code>isFadeIn</code> environment value</td><td>A selectable chip is <code>Toggle(isOn:) { Label(…) }.toggleStyle(.button)</code>; a row of chips is an <code>HStack</code> in a <code>ScrollView(.horizontal)</code> or a SwiftUI <code>Layout</code>.</td></tr>
<tr><td><code>Tabs</code>, <code>Tab</code></td><td>SwiftUI segmented control: <code>Picker(…).pickerStyle(.segmented)</code>; the default segment is the selection's starting value (see Layout and metrics › Segmented control).</td></tr>
<tr><td><code>HorizontalScroll</code>, <code>HorizontalScrollItemWidth</code>, <code>HorizontalScrollItemHeight</code></td><td><code>ScrollView(.horizontal) { HStack { … } }</code>; for snapping add <code>.scrollTargetLayout()</code> and <code>.scrollTargetBehavior(.viewAligned)</code>.</td></tr></table>
<h2>Accessibility (both variants)</h2>
<ul><li><code>Progress</code> tells VoiceOver its percentage ("45 percent"); the <code>.zuper</code> bar was silent. No visual change.</li>
<li>Toasts are announced to VoiceOver when they appear (they were silent). No visual change.</li></ul>
<h2>Changed look (both variants)</h2>
<ul><li><code>Switch</code> is Apple's green switch everywhere; the blue capsule is removed. New optional <code>accessibilityLabel:</code>.</li>
<li><b>Status colours are iOS's</b> (decision C3): the Blue, Green, Orange, Red and Indico tokens are now the system colours (Normal), a readable shade for text (Dark, 4.5:1 or more) and a 15 % tint (Light), in light and dark. Filled badges and status / destructive buttons use a deeper shade behind their white text. Checkbox, Radio, the field focus ring and help text use blue instead of indigo. Affects Alert, Badge, BadgeList, Button, ButtonLink, Checkbox, Collapse, DropDown, Icon, InputField, ListChoice, NotificationBadge, Radio, Timeline and ZText, and every app view using these tokens.</li>
<li><b>Neutral colours are iOS's</b> (decision C4): Ink (text), Icon, Cloud (lines, fills), White (cards) and Screen are now iOS's semantic colours. Light mode looks almost the same (main text true black); in dark mode the navy background becomes black and secondary text becomes grey instead of near-white, so screens have a clear hierarchy. Secondary text is iOS's grey at 75 % to stay at 4.5:1 or more. Product (brand) is unchanged.</li></ul>
<h2>Deprecated (removed in the next major)</h2>
<table><tr><th>Deprecated</th><th>Use instead</th></tr>
<tr><td><code>Heading(_:style:…)</code></td><td><code>Text(_:size:weight:)</code> + <code>.accessibilityAddTraits(.isHeader)</code></td></tr>
<tr><td><code>ZText(…, isSelectable:)</code></td><td><code>Text(…)</code> + <code>.textSelection(.enabled)</code></td></tr>
<tr><td><code>NotificationBadge(_:style:)</code></td><td><code>Badge(_:style:)</code> (circle for one digit, capsule for more); <code>.badge(n)</code> in a List row or tab bar.</td></tr>
<tr><td><code>Illustration(_:bundle:layout:)</code></td><td><code>Image(name, bundle:).resizable().scaledToFit()</code> (+ <code>.frame(maxHeight:)</code>). EmptyState / Dialog <code>imgName:</code> unchanged.</td></tr></table>
<h2>Migrating the app</h2><ol><li>Bump <code>from: "3.0.0"</code> to <code>from: "4.0.5"</code> or later in every module <code>Package.swift</code> and pin it in each <code>Package.resolved</code> (done in the app: PR #2693, 13 Dec 2026, 4.0.5).</li>
<li>Fix the deprecation warnings: 17 Heading, 60 isSelectable, 4 Illustration, 2 NotificationBadge (migration PR pending).</li></ol>"""

(SITE / "components").mkdir(parents=True, exist_ok=True)
for slug, title in PAGES:
    (SITE / f"{slug}.html").write_text(page(title, GUIDE[slug], slug))
for c in COMPONENTS:
    (SITE / "components" / f"{c['name']}.html").write_text(component_page(c))
print(f"{len(PAGES)} guide pages, {len(COMPONENTS)} component pages -> {SITE}")
