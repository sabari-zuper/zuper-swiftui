from PIL import Image
import sys
for o in sys.argv[1:]:
    r=[]
    for side in ('apple','zuper'):
        im=Image.open(f'{o}/light/Disclosure-{side}.png').convert('RGB'); W,H=im.size; px=im.load(); x=W//2
        bg=sum(px[4,H//2]); y=150
        while abs(sum(px[x,y])-bg)<10: y+=1
        top=y; card=sum(px[x,top+3]); seps=[]
        while y<H-10 and abs(sum(px[x,y])-bg)>=10:
            c=sum(px[x,y])
            if 6<abs(c-card)<200 and abs(sum(px[x,y-3])-card)<3: seps.append(y)
            y+=1
        g=[]
        for s in seps:
            if not g or s-g[-1]>4: g.append(s)
        pts=[top]+g+[y]; r.append([round((b-a)/3,1) for a,b in zip(pts,pts[1:])][:3])
    print(o,'apple',r[0],'zuper',r[1])
