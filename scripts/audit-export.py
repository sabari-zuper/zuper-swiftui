#!/usr/bin/env python3
# Run after scripts/audit-capture.sh (screens in /tmp/zsw-audit).
# Exports Apple | Zuper .native pairs for the guide as JPEGs.
import sys
from PIL import Image, ImageDraw
import pathlib; OUT=str(pathlib.Path(__file__).resolve().parent.parent/'Docs/site/images/audit')
SETS=[('iOS27','light'),('iOS27','dark'),('iOS27','accessibility'),('iOS26','light'),('iOS17','light')]
n=0
for page in ('List','Form','Disclosure','Controls','Text','Empty','Alert','Icons','Sections','Values','Rows','Disclosure','BL','Buttons','Links','Switches','Checks','Picks','Progress','Inline','Redact'):
    for o,m in SETS:
        try:
            a=Image.open(f'/tmp/zsw-audit/{o}/{m}/{page}-apple.png').convert('RGB'); z=Image.open(f'/tmp/zsw-audit/{o}/{m}/{page}-zuper.png').convert('RGB')
        except FileNotFoundError: continue
        w=360; a=a.resize((w,int(a.height*w/a.width))); z=z.resize((w,int(z.height*w/z.width)))
        c=Image.new('RGB',(w*2+12,a.height),'white'); c.paste(a,(0,0)); c.paste(z,(w+12,0))
        c.save(f'{OUT}/{page}-{o}-{m}.jpg',quality=80,optimize=True); n+=1
print(n)
