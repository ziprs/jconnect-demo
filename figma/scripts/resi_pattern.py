"""resi_pattern.png: Figma TILE image fill of resi paper (node 55029:55957), scalingFactor 0.517, opacity 0.07.
Output = one tile at 3x logical size, white->alpha, 7% opacity baked. Tile with ImageRepeat.repeat at scale 3."""
import os, numpy as np
from PIL import Image
HERE=os.path.dirname(os.path.abspath(__file__)); RAW=os.path.join(HERE,'..','raw'); OUT=os.path.join(HERE,'..','..','assets','images')
t=Image.open(os.path.join(RAW,'resi_tile.img')).convert('RGBA')
sf=0.5169544816017151; W,H=round(t.size[0]*sf*3),round(t.size[1]*sf*3)
t=t.resize((W,H),Image.LANCZOS)
a=np.asarray(t).astype(float)/255; inv=1-a[...,:3]; al=inv.max(2)
with np.errstate(divide='ignore',invalid='ignore'): col=np.where(al[...,None]>0,1-inv/al[...,None],0)
al=al*a[...,3]*0.07
Image.fromarray((np.dstack([np.clip(col,0,1),al])*255).round().astype(np.uint8),'RGBA').save(os.path.join(OUT,'resi_pattern.png'))
print(W,H, 'corner alpha src', np.asarray(Image.open(os.path.join(RAW,'resi_tile.img')).convert('RGBA'))[0,0])
