"""Generate dist/favicon.ico (16/32/48) from site accent color. Pillow only, no new deps."""
from PIL import Image, ImageDraw

ACCENT = (14, 111, 158)  # #0e6f9e from global.css

size = 48
img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
d = ImageDraw.Draw(img)
r = size * 0.38
cx = cy = size / 2
d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=ACCENT + (255,))

img.save("dist/favicon.ico", format="ICO", sizes=[(16, 16), (32, 32), (48, 48)])
print("favicon.ico written (16/32/48)")
