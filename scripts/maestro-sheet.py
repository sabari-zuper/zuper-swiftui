#!/usr/bin/env python3
"""Evidence sheet from the Maestro screenshots (real simulator, so Liquid Glass and UIKit controls render):
rows = light / dark / accessibility, columns = .zuper (before) | .native (after), first screen of each.

    scripts/maestro-sheet.py Button Switch …
Input: /tmp/zsw-maestro/iOS<26|17>/<variant>/<mode>/<Component>-p1.png
Output: /tmp/zsw-evidence/<Component>-maestro-iOS<26|17>.png
"""
import pathlib, sys
from PIL import Image, ImageDraw

SRC = pathlib.Path("/tmp/zsw-maestro"); OUT = pathlib.Path("/tmp/zsw-evidence"); OUT.mkdir(exist_ok=True)
MODES = ["light", "dark", "accessibility"]
W = 360  # each screenshot scaled to this width

for name in sys.argv[1:]:
    for os in ("iOS26", "iOS17"):
        cells = []
        for mode in MODES:
            row = []
            for variant in ("zuper", "native"):
                p = SRC / os / variant / mode / f"{name}-p1.png"
                im = Image.open(p).convert("RGB") if p.exists() else Image.new("RGB", (W, W), "white")
                im = im.resize((W, int(im.height * W / im.width)))
                row.append(im)
            cells.append(row)
        h = cells[0][0].height
        sheet = Image.new("RGB", (40 + 2 * W + 30, 36 + len(MODES) * (h + 10)), "white")
        d = ImageDraw.Draw(sheet)
        d.text((10, 10), f"{name} · {os} · Maestro on simulator", fill="black")
        d.text((40 + W // 2 - 40, 22), "before · .zuper", fill="black")
        d.text((40 + W + 30 + W // 2 - 40, 22), "after · .native", fill="black")
        for r, row in enumerate(cells):
            y = 36 + r * (h + 10)
            d.text((4, y + h // 2), MODES[r][:5], fill="black")
            for c, im in enumerate(row):
                sheet.paste(im, (40 + c * (W + 30), y))
        out = OUT / f"{name}-maestro-{os}.png"
        sheet.save(out)
        print(out)
