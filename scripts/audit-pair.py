#!/usr/bin/env python3
"""Apple | Zuper .native side by side: python3 scripts/audit-pair.py <iOS27|iOS26|iOS17> <light|dark|accessibility> <Page>
Reads /tmp/zsw-audit/<os>/<mode>/<Page>-<apple|zuper>.png (scripts/audit-capture.sh), writes pair-<Page>-<os>-<mode>.png there."""
import sys
from PIL import Image, ImageDraw
os_, mode, page = sys.argv[1:4]
a = Image.open(f'/tmp/zsw-audit/{os_}/{mode}/{page}-apple.png').convert('RGB')
z = Image.open(f'/tmp/zsw-audit/{os_}/{mode}/{page}-zuper.png').convert('RGB')
w = 420; a = a.resize((w, int(a.height * w / a.width))); z = z.resize((w, int(z.height * w / z.width)))
c = Image.new('RGB', (w * 2 + 20, a.height + 24), 'white'); d = ImageDraw.Draw(c)
d.text((8, 4), f'{page} {os_} {mode}  APPLE', fill='black'); d.text((w + 28, 4), 'ZUPER .native', fill='black')
c.paste(a, (0, 24)); c.paste(z, (w + 20, 24)); c.save(f'/tmp/zsw-audit/pair-{page}-{os_}-{mode}.png')
