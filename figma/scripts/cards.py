"""Composite savings cards WITHOUT dynamic text: raw image fill (FILL/cover) + Figma linear-gradient overlays + rounded mask."""
import numpy as np
from PIL import Image, ImageDraw
import os
S=3
HERE=os.path.dirname(os.path.abspath(__file__)); RAW=os.path.join(HERE,'..','raw'); OUT=os.path.join(HERE,'..','..','assets','images')

def cover(img,w,h):
    iw,ih=img.size; s=max(w/iw,h/ih); nw,nh=round(iw*s),round(ih*s)
    img=img.resize((nw,nh),Image.LANCZOS); l=(nw-w)//2; t=(nh-h)//2
    return img.crop((l,t,l+w,t+h))

def gradient(w,h,handles,stops,opacity=1.0):
    p0,p1,p2=[np.array([q['x'],q['y']]) for q in handles]
    A=np.stack([p1-p0,p2-p0],axis=1); Ai=np.linalg.inv(A)
    ys,xs=np.mgrid[0:h,0:w]; pts=np.stack([(xs+0.5)/w-p0[0],(ys+0.5)/h-p0[1]],axis=0).reshape(2,-1)
    t=np.clip((Ai@pts)[0],0,1).reshape(h,w)
    pos=[s['position'] for s in stops]; out=np.zeros((h,w,4))
    for ci,k in enumerate('rgba'):
        out[...,ci]=np.interp(t,pos,[s['color'][k] for s in stops])
    out[...,3]*=opacity
    return Image.fromarray((out*255).round().astype(np.uint8),'RGBA')

def rounded(img,r):
    m=Image.new('L',img.size,0); ImageDraw.Draw(m).rounded_rectangle((0,0,img.size[0]-1,img.size[1]-1),r,fill=255)
    a=np.minimum(np.array(img.getchannel('A')),np.array(m)); img.putalpha(Image.fromarray(a)); return img

W,H=243*S,153*S
# GOLD: instance image fill + frame 'Frame 26087388' (0,8,243,145) gradient (text children excluded)
g=cover(Image.open(os.path.join(RAW,'card_gold_fill.img')).convert('RGBA'),W,H)
gr=gradient(243*S,145*S,[{"x":0.4032921994113753,"y":0.6129222066604938},{"x":0.29218106324538706,"y":1.0965822968127967},{"x":0.16146215433522387,"y":0.4727837698581061}],
   [{"color":{"r":0.8784313797950745,"g":0.6470588445663452,"b":0.0,"a":0.0},"position":0.0},{"color":{"r":0.8999999761581421,"g":0.7283897995948792,"b":0.0,"a":1.0},"position":1.0}])
gm=Image.new('L',gr.size,0); ImageDraw.Draw(gm).rounded_rectangle((0,0,gr.size[0]-1,gr.size[1]-1),10*S,fill=255)
gr.putalpha(Image.fromarray(np.minimum(np.array(gr.getchannel('A')),np.array(gm))))
g.alpha_composite(gr,(0,8*S))
rounded(g,10*S).save(os.path.join(OUT,'card_simpeda_gold.png'))
# SILVER: rect image fill + two identical gradient frames (opacity 0.7 each), all 243x153
s=cover(Image.open(os.path.join(RAW,'card_silver_fill.img')).convert('RGBA'),W,H)
hs=[{"x":0.5823045581508858,"y":-0.026143693423203773},{"x":0.1193415515007048,"y":0.8660131156378377},{"x":0.13622615362036505,"y":-0.6100538222013357}]
st=[{"color":{"r":0,"g":0,"b":0,"a":0.0},"position":0.0},{"color":{"r":1,"g":1,"b":1,"a":1.0},"position":1.0}]
for _ in range(2): s.alpha_composite(rounded(gradient(W,H,hs,st,0.7),10*S))
rounded(s,10*S).save(os.path.join(OUT,'card_siklus.png'))
print('ok')
