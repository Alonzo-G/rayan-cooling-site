# Generate brand-safe illustration images for the homepage: abstract
# cooling product sketches (no real product photos => no unverified claims).
from PIL import Image, ImageDraw, ImageFont

OUT = r"D:\AI-Agent-Project\降温材料外贸站\site\src\assets"

def base(w, h):
    img = Image.new("RGB", (w, h), "#F2F8FA")
    d = ImageDraw.Draw(img)
    # soft gradient top
    for y in range(h // 3):
        t = y / (h / 3)
        d.line([(0, y), (w, y)], fill=(int(234 - 10 * t), int(244 - 8 * t), int(248 - 6 * t)))
    return img, d

def font(sz):
    try:
        return ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", sz)
    except OSError:
        return ImageFont.load_default()

def save(img, name):
    img.save(f"{OUT}\\{name}", optimize=True)
    print("saved", name)

# 1. Cooling vest outline
img, d = base(800, 520)
cx, cy = 400, 240
# vest body
d.polygon([(cx-120, cy-140),(cx+120, cy-140),(cx+150, cy+40),(cx+90, cy+180),(cx-90, cy+180),(cx-150, cy+40)], outline="#1D5A73", width=6, fill="#CFE7EF")
# zipper line
d.line([(cx, cy-140),(cx, cy+180)], fill="#1D5A73", width=4)
# collar
d.arc([cx-60, cy-175, cx+60, cy-105], 0, 180, fill="#1D5A73", width=6)
# ice packs inside (dashed rectangles)
for i, x in enumerate([cx-95, cx+15]):
    d.rectangle([x, cy-60, x+80, cy+80], outline="#2E86AB", width=3)
    for yy in range(cy-40, cy+80, 24):
        d.line([(x+8, yy),(x+72, yy)], fill="#8FC3D9", width=2)
d.text((cx-150, 430), "Cooling Vest — PCM panel layout (schematic)", font=font(26), fill="#1D5A73")
save(img, "cat-vest.png")

# 2. Neck wrap
img, d = base(800, 520)
d.arc([200, 140, 600, 460], 20, 340, fill="#1D5A73", width=34)
d.arc([230, 170, 570, 430], 30, 330, fill="#8FC3D9", width=14)
d.text((250, 430), "Cooling Neck Wrap — worn-state (schematic)", font=font(26), fill="#1D5A73")
save(img, "cat-neck-wrap.png")

# 3. Seat cushion
img, d = base(800, 520)
d.rounded_rectangle([180, 180, 620, 380], 40, outline="#1D5A73", width=6, fill="#CFE7EF")
d.rounded_rectangle([220, 220, 580, 340], 24, outline="#2E86AB", width=3)
d.text((190, 430), "Cooling Seat Cushion — top view (schematic)", font=font(26), fill="#1D5A73")
save(img, "cat-cushion.png")

# 4. Cold chain pack
img, d = base(800, 520)
d.rounded_rectangle([240, 150, 560, 400], 24, outline="#1D5A73", width=6, fill="#CFE7EF")
for yy in range(190, 400, 52):
    d.line([(260, yy), (540, yy)], fill="#8FC3D9", width=3)
d.text((210, 430), "Cold Chain Pack — panel stack (schematic)", font=font(26), fill="#1D5A73")
save(img, "cat-cold-chain.png")

print("ALL DONE")
