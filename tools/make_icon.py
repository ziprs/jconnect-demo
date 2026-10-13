"""Ikon launcher: ikon JConnect asli + pil emas 'DEMO' di bawah tengah."""
import sys
from PIL import Image, ImageDraw, ImageFont

src, out = sys.argv[1], sys.argv[2]
im = Image.open(src).convert('RGBA').resize((1024, 1024), Image.LANCZOS)
d = ImageDraw.Draw(im)
font = ImageFont.truetype('assets/fonts/PlusJakartaSans-ExtraBold.ttf', 112)
text = 'DEMO'
w = d.textlength(text, font=font)
pw, ph = w + 110, 150
x0, y0 = (1024 - pw) / 2, 1024 - ph - 70
d.rounded_rectangle([x0, y0, x0 + pw, y0 + ph], radius=ph / 2, fill=(211, 173, 37, 255), outline=(255, 255, 255, 255), width=8)
d.text(((1024 - w) / 2, y0 + 8), text, font=font, fill=(47, 47, 50, 255))
im.convert('RGB').save(out)
print('ok', out)
