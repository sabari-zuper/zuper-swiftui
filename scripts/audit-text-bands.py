#!/usr/bin/env python3
# Text line bands (top, height, x in pt) in a screenshot region: python3 scripts/audit-text-bands.py <png> x0 x1 y0 y1

from PIL import Image
import sys
def bands(path, x0pt, x1pt, y0pt, y1pt):
    im=Image.open(path).convert('RGB'); px=im.load()
    x0,x1,y0,y1=[int(v*3) for v in (x0pt,x1pt,y0pt,y1pt)]
    out=[]; cur=None
    for y in range(y0,y1):
        base=px[x1-2,y]  # card colour at right side of region
        ink=[x for x in range(x0,x1-40) if abs(sum(px[x,y])-sum(base))>90]
        if ink:
            if cur is None: cur=[y,y,min(ink)]
            else: cur[1]=y; cur[2]=min(cur[2],min(ink))
        elif cur: out.append(cur); cur=None
    return [(round(a/3,1),round((b-a+1)/3,1),round(c/3,1)) for a,b,c in out]
f, x0,x1,y0,y1 = sys.argv[1], *map(float, sys.argv[2:6])
for b in bands(f,x0,x1,y0,y1): print('  top %.1f  h %.1f  x %.1f'%b)
