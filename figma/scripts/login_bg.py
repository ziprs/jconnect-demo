"""login_bg.png / splash_bg.png: frame IMAGE fills (scaleMode FILL) of Login (55110:271537/272045, imageRef d53d44...) and
Splash Screen (52898:130324, imageRef f3e0bc...) at 382x812 @3x. Splash adds its white bottom fade frame (opacity 0.5)."""
import os
from PIL import Image
HERE=os.path.dirname(os.path.abspath(__file__)); RAW=os.path.join(HERE,'..','raw'); OUT=os.path.join(HERE,'..','..','assets','images')
ns={"__file__":os.path.join(HERE,"cards.py")}; exec(open(os.path.join(HERE,'cards.py')).read().split("W,H=243*S")[0],ns)
W,H=382*3,812*3
lg=Image.new('RGBA',(W,H),(255,255,255,255)); lg.alpha_composite(ns['cover'](Image.open(os.path.join(RAW,'login_bg_fill.img')).convert('RGBA'),W,H)); lg.convert('RGB').save(os.path.join(OUT,'login_bg.png'))  # flatten on white (fill has transparent areas)
sp=ns['cover'](Image.open(os.path.join(RAW,'splash_bg_fill.img')).convert('RGBA'),W,H)
gr=ns['gradient'](W,H,[{"x":0.5,"y":0.3429803016503743},{"x":0.5,"y":1.0},{"x":0.17149011303472683,"y":0.3429803034518667}],
   [{"color":{"r":1,"g":1,"b":1,"a":0.0},"position":0.0},{"color":{"r":1,"g":1,"b":1,"a":1.0},"position":1.0}],0.5)
sp.alpha_composite(gr); base=Image.new('RGBA',(W,H),(255,255,255,255)); base.alpha_composite(sp); sp=base.convert('RGB'); sp.save(os.path.join(OUT,'splash_bg.png')); print('bg ok')
