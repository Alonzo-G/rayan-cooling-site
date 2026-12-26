# Generate a 1200x630 OG cover image with Pillow.
from PIL import Image, ImageDraw, ImageFont

W, H = 1200, 630
img = Image.new('RGB', (W, H), '#0E2A3A')  # deep cool navy
d = ImageDraw.Draw(img)

# subtle gradient bands
for i in range(H):
    t = i / H
    r = int(14 + 10 * t)
    g = int(42 + 18 * t)
    b = int(58 + 24 * t)
    d.line([(0, i), (W, i)], fill=(r, g, b))

# accent diagonal lines (cooling motif)
for x in range(-200, W + 200, 90):
    d.line([(x, H), (x + 300, 0)], fill=(38, 108, 138, 60), width=2)

try:
    font_big = ImageFont.truetype('C:/Windows/Fonts/arialbd.ttf', 72)
    font_mid = ImageFont.truetype('C:/Windows/Fonts/arial.ttf', 34)
    font_small = ImageFont.truetype('C:/Windows/Fonts/arial.ttf', 26)
except OSError:
    font_big = font_mid = font_small = ImageFont.load_default()

d.text((80, 200), 'RAYAN COOLING', font=font_big, fill='#EAF4F8')
d.text((80, 310), 'B2B Cooling Products for Global Programs', font=font_mid, fill='#9CC6D6')
d.text((80, 380), 'Cooling vests · Neck wraps · Seat cushions · Pet cooling · Cold chain', font=font_small, fill='#7FA9B8')
d.text((80, 470), 'www.rayanglb.com', font=font_mid, fill='#4FC3F7')

img.save(r'D:\AI-Agent-Project\降温材料外贸站\site\public\og-cover.png', optimize=True)
print('OG image saved')
