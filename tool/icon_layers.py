# Builds the app icon files in assets/icon/ from one 1024x1024 square PNG:
#   app_icon.png             the artwork (iOS, web, older Android)
#   app_icon_background.png  Android adaptive background: the artwork's radial gradient, stretched
#   app_icon_foreground.png  Android adaptive foreground: the artwork with soft edges
# It also removes the Gemini sparkle watermark (bottom-right) and writes a preview sheet.
# The gradient matching assumes a centred radial background, like the current icon.
#
# Usage (needs Pillow + NumPy, e.g. in a venv):
#   python tool/icon_layers.py <source.png> assets/icon /tmp/icon-preview.png
#   dart run flutter_launcher_icons
#   git checkout ios/Runner.xcodeproj/project.pbxproj   # the tool wrongly edits an unrelated setting
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

src, out, prev = sys.argv[1], sys.argv[2], sys.argv[3]
img = np.asarray(Image.open(src).convert("RGB")).astype(np.float32)
H, W, _ = img.shape
cx, cy = (W - 1) / 2, (H - 1) / 2

# 1) Remove the Gemini sparkle (bottom-right): the background is a centred radial gradient,
#    so the mirrored bottom-left patch is plain background at the same distance.
x0, x1, y0, y1 = 850, 960, 850, 960
img[y0:y1, x0:x1] = img[y0:y1, W - x1:W - x0][:, ::-1]
clean = Image.fromarray(img.clip(0, 255).astype(np.uint8))
clean.save(f"{out}/app_icon.png")

# 2) Background colour as a function of distance from the centre, sampled outside the artwork's box.
yy, xx = np.mgrid[0:H, 0:W]
r = np.hypot(xx - cx, yy - cy)
outside = (xx < 180) | (xx > 865) | (yy < 150) | (yy > 875)
ri = r.astype(int)
maxr = ri.max()
prof = np.zeros((maxr + 1, 3), np.float32)
have = np.zeros(maxr + 1, bool)
for k in range(maxr + 1):
    m = outside & (ri == k)
    if m.sum() >= 8:
        prof[k] = np.median(img[m], axis=0)
        have[k] = True
idx = np.where(have)[0]
for c in range(3):
    prof[:, c] = np.interp(np.arange(maxr + 1), idx, prof[idx, c])

# 3) Android adaptive icon. flutter_launcher_icons insets the foreground by 16% on each side, so the
#    artwork ends up at 68% size: safe from round/squircle masks. The background is the same gradient
#    stretched by that factor, so foreground and background meet without a seam.
scale = 1 - 2 * 0.16
bg_r = np.clip(r / scale, 0, maxr).astype(int)   # stretched gradient = exactly what the shrunk art has behind it
bg = Image.fromarray(prof[bg_r].clip(0, 255).astype(np.uint8))
bg.save(f"{out}/app_icon_background.png")

# Foreground: the full artwork with soft edges (only the plain gradient fades out).
fg = clean.convert("RGBA")
alpha = Image.new("L", (W, H), 0)
feather = 50
ImageDraw.Draw(alpha).rectangle([feather, feather, W - 1 - feather, H - 1 - feather], fill=255)
fg.putalpha(alpha.filter(ImageFilter.GaussianBlur(feather / 2)))
fg.save(f"{out}/app_icon_foreground.png")

# Preview: legacy icon, adaptive in a circle and in a rounded square (Android shows the middle 72/108).
size = round(W * scale)
placed = Image.new("RGBA", (W, H), (0, 0, 0, 0))
small = fg.resize((size, size), Image.LANCZOS)
placed.paste(small, ((W - size) // 2, (H - size) // 2), small)
comp = Image.alpha_composite(bg.convert("RGBA"), placed)
crop = int(W * (1 - 72 / 108) / 2)
view = comp.crop((crop, crop, W - crop, H - crop)).resize((300, 300), Image.LANCZOS)
def masked(im, shape):
    m = Image.new("L", im.size, 0)
    d = ImageDraw.Draw(m)
    if shape == "circle":
        d.ellipse([0, 0, im.size[0] - 1, im.size[1] - 1], fill=255)
    else:
        d.rounded_rectangle([0, 0, im.size[0] - 1, im.size[1] - 1], radius=70, fill=255)
    o = Image.new("RGBA", im.size, (255, 255, 255, 255))
    o.paste(im, (0, 0), m)
    return o
sheet = Image.new("RGBA", (960, 340), (255, 255, 255, 255))
sheet.paste(masked(clean.resize((300, 300), Image.LANCZOS).convert("RGBA"), "rounded"), (10, 20))
sheet.paste(masked(view, "circle"), (330, 20))
sheet.paste(masked(view, "rounded"), (650, 20))
sheet.save(prev)
print("done")
