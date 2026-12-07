#!/usr/bin/env python3
"""Row heights between separators and the first row's text runs, Apple vs Zuper:
python3 scripts/audit-rows.py <Page> [iOS27 iOS26 iOS17] (screens from scripts/audit-capture.sh in /tmp/zsw-audit)."""
import sys
from PIL import Image
page = sys.argv[1]; oses = sys.argv[2:] or ['iOS27', 'iOS26', 'iOS17']
def rows(path):
    im = Image.open(path).convert('RGB'); W, H = im.size; px = im.load(); x = int(W * 0.6)
    out = []
    for y in range(150, H - 150):
        if sum(px[x, y - 3]) > 740 and sum(px[x, y + 3]) > 740 and 500 < sum(px[x, y]) < 720: out.append(y)
    g = []
    for y in out:
        if not g or y - g[-1] > 2: g.append(y)
    return [round((b - a) / 3, 1) for a, b in zip(g, g[1:])][:6]
for o in oses:
    for m in ('light', 'accessibility'):
        print(o, m, 'apple', rows(f'/tmp/zsw-audit/{o}/{m}/{page}-apple.png'), 'zuper', rows(f'/tmp/zsw-audit/{o}/{m}/{page}-zuper.png'))
