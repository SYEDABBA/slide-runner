# Decodes the user's key art (assets/brand/keyart.b64) into app icon + splash assets.
import base64, os
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
BRAND = os.path.join(HERE, "..", "assets", "brand")
os.makedirs(BRAND, exist_ok=True)

with open(os.path.join(BRAND, "keyart.b64"), "r") as f:
    raw = base64.b64decode(f.read().strip())
jpg = os.path.join(BRAND, "keyart.jpg")
with open(jpg, "wb") as f:
    f.write(raw)
img = Image.open(jpg).convert("RGB")
W, H = img.size
print("key art", W, H)

# Splash: full art, max 1024
sp = img.copy()
sp.thumbnail((1024, 1024), Image.LANCZOS)
sp.save(os.path.join(BRAND, "splash.png"))

# Main launcher icon 192: center square crop of full art
side = min(W, H)
cx, cy = W // 2, H // 2
main_sq = img.crop((cx - side//2, cy - side//2, cx + side//2, cy + side//2)).resize((192, 192), Image.LANCZOS)
main_sq.save(os.path.join(BRAND, "icon_main_192.png"))

# Adaptive foreground 432: logo zone (top ~62% of art holds the SLIDE RUNNER title),
# squared with transparent padding (safe zone for mask)
logo = img.crop((int(W*0.08), int(H*0.02), int(W*0.92), int(H*0.62)))
lw, lh = logo.size
sq = max(lw, lh)
fg = Image.new("RGBA", (sq, sq), (0, 0, 0, 0))
fg.paste(logo.convert("RGBA"), ((sq - lw)//2, (sq - lh)//2))
# pad 20% margin for adaptive mask safe zone
inner = int(sq * 0.8)
fg2 = Image.new("RGBA", (sq, sq), (0, 0, 0, 0))
fg_small = fg.resize((inner, inner), Image.LANCZOS)
fg2.paste(fg_small, ((sq - inner)//2, (sq - inner)//2), fg_small)
fg2.resize((432, 432), Image.LANCZOS).save(os.path.join(BRAND, "icon_fg_432.png"))

# Adaptive background 432: average sky color from top-left corner
px = img.crop((0, 0, W//4, H//6)).resize((1, 1), Image.BOX).getpixel((0, 0))
Image.new("RGB", (432, 432), px).save(os.path.join(BRAND, "icon_bg_432.png"))
print("bg color", px)
print("BRAND DONE")
