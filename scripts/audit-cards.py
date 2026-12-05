#!/usr/bin/env python3
"""Card (section) tops and heights, Apple vs Zuper, on the light captures: python3 scripts/audit-cards.py <Page>."""
import sys
from PIL import Image
page = sys.argv[1]
def cards(path):
    im = Image.open(path).convert('RGB'); W, H = im.size; px = im.load(); x = int(200 * 3); bg = sum(px[4, H // 2])
    sp = []; inside = False
    for y in range(150, H - 100):
        card = sum(px[x, y]) - bg > 8
        if card and not inside: top = y; inside = True
        if not card and inside: inside = False; sp.append((round(top / 3, 1), round((y - top) / 3, 1)))
    return [s for s in sp if s[1] > 20]
for o in (sys.argv[2:] or ['iOS27', 'iOS26', 'iOS17']):
    a = cards(f'/tmp/zsw-audit/{o}/light/{page}-apple.png'); z = cards(f'/tmp/zsw-audit/{o}/light/{page}-zuper.png')
    print(o, 'apple', a); print('      zuper', z)
    print('      gaps apple', [round(a[i+1][0] - a[i][0] - a[i][1], 1) for i in range(len(a) - 1)])
    print('      gaps zuper', [round(z[i+1][0] - z[i][0] - z[i][1], 1) for i in range(len(z) - 1)])
