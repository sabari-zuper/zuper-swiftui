#!/usr/bin/env python3
"""Zuper colour tokens vs the native (system) colour for their role, light and dark (IOS-4997).

1. Resolve the colours on the iOS 27 simulator:
   xcodebuild test -scheme Zuper-Package -destination 'platform=iOS Simulator,id=<sim>' \
     -only-testing:SnapshotTests/ColorDumpTests 2>&1 | grep '^COLOR|' > /tmp/colors.txt
2. python3 scripts/color-compare.py /tmp/colors.txt   -> Docs/guide/colors.json (read by build-docs.py)
"""
import json, math, pathlib, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
raw = {}
for line in open(sys.argv[1] if len(sys.argv) > 1 else "/tmp/colors.txt"):
    if not line.startswith("COLOR|"):
        continue
    _, kind, name, light, dark = line.strip().split("|")
    if light == "missing":
        continue
    parse = lambda s: tuple(float(v) for v in s.split(","))
    raw[(kind, name)] = (parse(light), parse(dark))

CARD = {"light": (255, 255, 255), "dark": (28, 28, 30)}       # secondarySystemGroupedBackground
PLAIN = {"light": (255, 255, 255), "dark": (0, 0, 0)}         # systemBackground


def over(c, bg):
    r, g, b, a = c
    return tuple(round(c_ * a + b_ * (1 - a)) for c_, b_ in zip((r, g, b), bg))


def tint(name, mode):  # a status colour at 15 % over the card, as native tinted backgrounds
    c = raw[("system", name)][0 if mode == "light" else 1]
    return over((c[0], c[1], c[2], 0.15), CARD[mode]) + (1.0,)


def lab(rgb):
    def lin(v):
        v /= 255
        return v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4
    r, g, b = (lin(v) for v in rgb)
    x, y, z = (0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047, 0.2126 * r + 0.7152 * g + 0.0722 * b, (0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883
    f = lambda t: t ** (1 / 3) if t > 0.008856 else 7.787 * t + 16 / 116
    return 116 * f(y) - 16, 500 * (f(x) - f(y)), 200 * (f(y) - f(z))


def delta(a, b):
    return math.dist(lab(a), lab(b))


def lum(rgb):
    def lin(v):
        v /= 255
        return v / 12.92 if v <= 0.03928 else ((v + 0.055) / 1.055) ** 2.4
    r, g, b = (lin(v) for v in rgb)
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def contrast(fg, bg):
    l1, l2 = sorted((lum(fg), lum(bg)), reverse=True)
    return (l1 + 0.05) / (l2 + 0.05)


# Token -> native role. "text" roles get a contrast ratio against the card. "*" = what native already does today.
def role(token):
    base = token.replace(" Hover", "").replace(" Active", "")
    state = token != base
    m = {
        "Ink Dark": ("label", "text", True), "Ink Normal": ("secondaryLabel", "text", True), "Ink Light": ("tertiaryLabel", "text", True),
        "Icon Primary": ("label", "text", False), "Icon Secondary": ("secondaryLabel", "text", False),
        "Cloud Light": ("tertiarySystemFill", "fill", False), "Cloud Normal": ("opaqueSeparator", "line", False),
        "Cloud Dark": ("systemGray4", "fill", False),
        "White": ("secondarySystemGroupedBackground", "surface", True), "White Darker": ("secondarySystemGroupedBackground", "surface", True),
        "White Lighter": ("systemBackground", "surface", False), "Screen": ("systemGroupedBackground", "surface", False),
        "Product Normal": ("label", "brand", False), "Product Light": ("systemGray5", "brand", False), "Product Dark": ("label", "brand", False),
        "Product Normal v2": (None, "brand", False), "Product Light v2": (None, "brand", False), "Product Dark v2": (None, "brand", False),
        "Indico Normal": ("systemIndigo", "status", False), "Indico Dark": ("systemIndigo", "text", False), "Indico Light": ("systemIndigo@15", "tint", False),
    }
    for fam, sysname, text in (("Blue", "systemBlue", "blueText"), ("Green", "systemGreen", "greenText"),
                               ("Orange", "systemOrange", "orangeText"), ("Red", "systemRed", "redText")):
        m[f"{fam} Normal"] = (sysname, "status", fam in ("Blue", "Red"))
        m[f"{fam} Dark"] = (text, "text", fam == "Blue")
        m[f"{fam} Light"] = (f"{sysname}@15", "tint", False)
    native, kind, today = m[base]
    # Pressed / hover steps that map to their own system colour (decision C4).
    own = {"Cloud Light Hover": "secondarySystemFill", "Cloud Light Active": "systemFill",
           "Cloud Normal Hover": "systemGray4", "Cloud Normal Active": "systemGray3",
           "Cloud Dark Hover": "systemGray3", "Cloud Dark Active": "systemGray2"}
    native = own.get(token, native)
    return base, state, native, kind, today


def native_value(native, mode):
    if native is None:
        return None
    if native.endswith("@15"):
        return tint(native[:-3], mode)
    return raw[("system", native)][0 if mode == "light" else 1]


families = ["Ink", "Icon", "Cloud", "White", "Screen", "Product", "Blue", "Green", "Orange", "Red", "Indico"]
rows = []
for (kind, name), (lt, dk) in raw.items():
    if kind != "token":
        continue
    base, state, native, rkind, today = role(name)
    entry = {"token": name, "family": next(f for f in families if name.startswith(f)), "state": state, "native": native,
             "kind": rkind, "today": today, "zuper": {}, "now": {}, "sys": {}, "delta": {}, "contrast": {}, "nowdelta": {}}
    for mode, z in (("light", lt), ("dark", dk)):
        n = native_value(native, mode)
        bg = CARD[mode]
        zc = over(z, bg)
        entry["zuper"][mode] = [round(v) for v in z[:3]] + [round(z[3], 3)]
        nw = raw.get(("now", name), (z, z))[0 if mode == "light" else 1]
        entry["now"][mode] = [round(v) for v in nw[:3]] + [round(nw[3], 3)]
        if n is not None:
            entry["nowdelta"][mode] = round(delta(over(nw, bg), over(n, bg)), 1)
            nc = over(n, bg)
            entry["sys"][mode] = [round(v) for v in n[:3]] + [round(n[3], 3)]
            entry["delta"][mode] = round(delta(zc, nc), 1)
            if rkind == "text":
                entry["contrast"][mode] = [round(contrast(zc, bg), 2), round(contrast(over(nw, bg), bg), 2)]
    nd = [v for v in entry["nowdelta"].values()]
    if entry["family"] == "Product":
        entry["status"] = "brand"           # Zuper's brand, unchanged in 4.0.0
    elif nd and max(nd) < 1.5:
        entry["status"] = "native"          # the token is the system colour
    else:
        entry["status"] = "adjusted"        # the system colour, tuned on purpose (75 % grey, readable text shade, pressed step)
    rows.append(entry)

order = {f: i for i, f in enumerate(families)}
rank = {"Dark": 0, "Normal": 1, "Light": 2}
def key(e):
    parts = e["token"].split()
    return (order[e["family"]], "v2" in e["token"], next((rank[p] for p in parts if p in rank), 3), e["state"], e["token"])
rows.sort(key=key)
out = ROOT / "Docs/guide/colors.json"
out.write_text(json.dumps({"source": "Resolved on the iOS 27.2 simulator by ColorDumpTests: the 3.0.13 asset, the token as defined today (4.0.0) and the native colour for its role; tinted natives are 15 % over the card colour.", "rows": rows}, indent=1))
print(f"{len(rows)} tokens -> {out}")
