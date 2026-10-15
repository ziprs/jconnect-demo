"""Login assets cropped from the scale-2 frame render (figma/frames/login__Login__55110-271537.png) and upscaled x1.5
to @3x, because the Figma images API hit a long 429 rate limit (Retry-After ~4.6 days, plan tier 'low').
Node references (same 'Login' component, instance 55110:272045 / 55110:271537)."""
import os, numpy as np
from PIL import Image, ImageDraw, ImageChops, ImageFilter
HERE=os.path.dirname(os.path.abspath(__file__)); OUT=os.path.join(HERE,'..','..','assets','images')
SRC=Image.open(os.path.join(HERE,'..','frames','login__Login__55110-271537.png')).convert('RGBA')
def crop3(x,y,w,h):  # logical px -> @2x crop -> @3x
    c=SRC.crop((x*2,y*2,(x+w)*2,(y+h)*2)); return c.resize((w*3,h*3),Image.LANCZOS)
def rounded(im,r):
    m=Image.new('L',(im.size[0]*4,im.size[1]*4),0); ImageDraw.Draw(m).rounded_rectangle((0,0,m.size[0]-1,m.size[1]-1),r*12,fill=255)
    im.putalpha(ImageChops.multiply(im.getchannel('A'),m.resize(im.size,Image.LANCZOS))); return im
def bg_flood_alpha(im,thr=0.80):
    a=np.asarray(im).astype(float)/255; rgb=a[...,:3]; light=rgb.min(2)>=thr
    m=Image.fromarray((light*255).astype(np.uint8)).convert('L').copy(); w,h=m.size
    for x in range(w):
        for y in (0,h-1):
            if m.getpixel((x,y))==255: ImageDraw.floodfill(m,(x,y),128)
    for y in range(h):
        for x in (0,w-1):
            if m.getpixel((x,y))==255: ImageDraw.floodfill(m,(x,y),128)
    core=np.asarray(m)==128
    bg=np.asarray(Image.fromarray((core*255).astype(np.uint8)).filter(ImageFilter.MaxFilter(5)))>0
    inv=1-rgb; c2a=np.minimum(1,inv.max(2)/0.35)
    with np.errstate(divide='ignore',invalid='ignore'): col=np.where(c2a[...,None]>0,1-inv/c2a[...,None],0)
    al=np.where(bg,c2a,1.0)
    col=np.where(bg[...,None],col,rgb)
    return Image.fromarray((np.dstack([np.clip(col,0,1),al])*255).round().astype(np.uint8),'RGBA')
def mono(im):
    """single-colour icon on light bg -> ink colour + alpha (bg estimated from border median)"""
    a=np.asarray(im.convert('RGB')).astype(float); L=a.mean(2)
    border=np.concatenate([L[0],L[-1],L[:,0],L[:,-1]]); bgL=np.median(border)
    k=np.unravel_index(L.argmin(),L.shape); ink=a[k]; inkL=L[k]
    al=np.clip((bgL-L)/(bgL-inkL),0,1); al[al<0.08]=0
    out=np.dstack([np.broadcast_to(ink,a.shape),al*255]).round().astype(np.uint8)
    return Image.fromarray(out,'RGBA')
save=lambda im,n: im.save(os.path.join(OUT,n))
save(rounded(crop3(286,528,64,64),20),'ic_fingerprint.png')
save(bg_flood_alpha(crop3(59,634,42,42)),'quick_tarik_tunai.png')
save(bg_flood_alpha(crop3(170,634,42,42)),'quick_ewallet.png')
save(bg_flood_alpha(crop3(281,634,42,42)),'quick_qris.png')
save(mono(crop3(42,473,24,24)),'ic_lock_outline.png')
save(mono(crop3(316,473,24,24)),'ic_eye_off.png')
save(mono(crop3(164,752,53,29)),'ic_chevron_up.png')
# logo mark: separable vector node 'vectorjconnect' inside the already-rendered @3x logo -> crop by alpha bbox
lg=Image.open(os.path.join(OUT,'logo_jconnect_color.png')); top=lg.crop((0,0,lg.size[0],315)); save(top.crop(top.getchannel('A').getbbox()),'logo_mark_color.png')
print('login crops ok')
