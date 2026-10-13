"""Copy scale-3 renders into assets/images and apply post-processing (avatar circle crop)."""
import os,shutil
from PIL import Image, ImageDraw
HERE=os.path.dirname(os.path.abspath(__file__)); R3=os.path.join(HERE,'..','raw','r3'); OUT=os.path.join(HERE,'..','..','assets','images')
for f in os.listdir(R3):
    if f.startswith('ref_') or not f.endswith('.png'): continue
    shutil.copy(os.path.join(R3,f),os.path.join(OUT,f))
# avatar: circular alpha mask (supersampled)
im=Image.open(os.path.join(OUT,'avatar_nasabah.png')).convert('RGBA'); w,h=im.size
m=Image.new('L',(w*4,h*4),0); ImageDraw.Draw(m).ellipse((0,0,w*4-1,h*4-1),fill=255); m=m.resize((w,h),Image.LANCZOS)
from PIL import ImageChops
im.putalpha(ImageChops.multiply(im.getchannel('A'),m)); im.save(os.path.join(OUT,'avatar_nasabah.png'))
print('done')

# --- crop drop-shadow padding to the node's bounding box, then rounded mask (Flutter draws the shadow) ---
import numpy as np
def crop_round(name, dx, dy, w, h, r):
    p=os.path.join(OUT,name); im=Image.open(p).convert('RGBA'); S=3
    im=im.crop((round(-dx*S),round(-dy*S),round(-dx*S)+round(w*S),round(-dy*S)+round(h*S)))
    if r:
        m=Image.new('L',(im.size[0]*4,im.size[1]*4),0); ImageDraw.Draw(m).rounded_rectangle((0,0,m.size[0]-1,m.size[1]-1),r*S*4,fill=255)
        m=m.resize(im.size,Image.LANCZOS); im.putalpha(ImageChops.multiply(im.getchannel('A'),m))
    im.save(p)
for n in ['ewallet_ovo','ewallet_gopay','ewallet_dana','ewallet_shopeepay']: crop_round(n+'.png',-4,0,72,93,25)
crop_round('pinjaman_1.png',-11,-15,224,100,25)
crop_round('promo_1.png',-11,-15,145,198,0)
crop_round('promo_2.png',-11,-15,145,182,0)
crop_round('promo_3.png',-11,-15,145,182,0)

# --- white background -> alpha (hybrid colour-to-alpha vs white: identical on white; saturated areas stay opaque) ---
def white_to_alpha(name, thr=0.80, seeds=()):
    """Make only the white BACKGROUND (light pixels connected to the image border) transparent.
    Enclosed whites (the '!' glyph, check mark, lock dots) stay opaque. Inside the bg region a
    colour-to-alpha vs white keeps soft edges/faint decorations identical on white surfaces."""
    p=os.path.join(OUT,name); im=Image.open(p).convert('RGBA'); a=np.asarray(im).astype(float)/255
    rgb=a[...,:3]; light=(rgb.min(axis=2)>=thr)
    m=Image.fromarray((light*255).astype(np.uint8)).convert('L').copy(); w,h=m.size
    for x in range(w):
        for y in (0,h-1):
            if m.getpixel((x,y))==255: ImageDraw.floodfill(m,(x,y),128)
    for y in range(h):
        for x in (0,w-1):
            if m.getpixel((x,y))==255: ImageDraw.floodfill(m,(x,y),128)
    for sd in seeds:  # enclosed background holes (e.g. lock shackle opening)
        if m.getpixel(sd)==255: ImageDraw.floodfill(m,sd,128)
    bg=np.asarray(m)==128
    # grow bg region by 2px so anti-aliased rims of bg-touching shapes also get colour-to-alpha
    bgi=Image.fromarray((bg*255).astype(np.uint8)).filter(__import__('PIL.ImageFilter',fromlist=['x']).MaxFilter(5)); bg=np.asarray(bgi)>0
    inv=1-rgb; c2a=np.minimum(1, inv.max(axis=2)/0.35)  # hybrid: solid colours stay opaque, AA edges fade
    with np.errstate(divide='ignore',invalid='ignore'):
        col=np.where(c2a[...,None]>0, 1-inv/c2a[...,None], 0)
    alpha=np.where(bg, c2a, 1.0)*a[...,3]
    col=np.where(bg[...,None], col, rgb)
    Image.fromarray((np.dstack([np.clip(col,0,1),alpha])*255).round().astype(np.uint8),'RGBA').save(p)
white_to_alpha('alert_icon.png'); white_to_alpha('success_check.png'); white_to_alpha('mpin_lock.png',seeds=[(352,233),(360,240)])
print('post done')
