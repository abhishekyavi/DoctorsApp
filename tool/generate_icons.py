"""Draws the BrightSmile Practice launcher, web and splash icons with Pillow.

Run from the repo root: python3 tool/generate_icons.py
"""
import os

from PIL import Image, ImageDraw, ImageFilter

NAVY = (11, 27, 63)
BLUE = (43, 125, 233)
SKY = (79, 195, 247)
AQUA = (46, 196, 182)
S = 2048  # supersampling canvas


def bezier(p0, p1, p2, p3, n=40):
    pts = []
    for i in range(n + 1):
        t = i / n
        u = 1 - t
        pts.append((
            u**3 * p0[0] + 3 * u * u * t * p1[0] + 3 * u * t * t * p2[0] + t**3 * p3[0],
            u**3 * p0[1] + 3 * u * u * t * p1[1] + 3 * u * t * t * p2[1] + t**3 * p3[1],
        ))
    return pts


def tooth_points(cx, cy, size):
    # Left half in unit space (x from 0 = centre line), mirrored for the right.
    left = [
        ((0.0, -0.30), (-0.08, -0.40), (-0.28, -0.42), (-0.36, -0.30)),
        ((-0.36, -0.30), (-0.46, -0.16), (-0.42, 0.02), (-0.36, 0.14)),
        ((-0.36, 0.14), (-0.30, 0.28), (-0.30, 0.42), (-0.22, 0.46)),
        ((-0.22, 0.46), (-0.14, 0.50), (-0.12, 0.30), (-0.08, 0.18)),
        ((-0.08, 0.18), (-0.05, 0.10), (0.0, 0.10), (0.0, 0.10)),
    ]
    half = []
    for seg in left:
        half += bezier(*seg)
    right = [(-x, y) for x, y in reversed(half)]
    return [(cx + x * size, cy + y * size) for x, y in half + right]


def gradient(size, c1, c2):
    img = Image.new('RGB', (size, size))
    px = img.load()
    for y in range(size):
        for x in range(size):
            t = (x + y) / (2 * (size - 1))
            px[x, y] = tuple(int(c1[i] + (c2[i] - c1[i]) * t) for i in range(3))
    return img


def draw_tooth(img, cx, cy, size):
    d = ImageDraw.Draw(img)
    # Soft shadow under the tooth.
    shadow = Image.new('L', img.size, 0)
    ImageDraw.Draw(shadow).polygon(tooth_points(cx, cy + size * 0.04, size), fill=90)
    shadow = shadow.filter(ImageFilter.GaussianBlur(size * 0.04))
    img.paste((5, 20, 60), (0, 0), shadow)
    d.polygon(tooth_points(cx, cy, size), fill=(255, 255, 255))
    # Sparkle.
    sx, sy, r = cx + size * 0.30, cy - size * 0.36, size * 0.11
    d.polygon([(sx, sy - r), (sx + r * 0.28, sy - r * 0.28), (sx + r, sy),
               (sx + r * 0.28, sy + r * 0.28), (sx, sy + r), (sx - r * 0.28, sy + r * 0.28),
               (sx - r, sy), (sx - r * 0.28, sy - r * 0.28)], fill=AQUA)


def rounded_mask(size, radius):
    m = Image.new('L', (size, size), 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, size - 1, size - 1), radius, fill=255)
    return m


BG_SMALL = gradient(256, NAVY, BLUE).resize((S, S), Image.BICUBIC)


def full_icon(radius_frac=0.22, tooth=0.62):
    img = BG_SMALL.copy()
    glow = Image.new('L', (S, S), 0)
    ImageDraw.Draw(glow).ellipse((S * 0.45, -S * 0.25, S * 1.25, S * 0.55), fill=110)
    glow = glow.filter(ImageFilter.GaussianBlur(S * 0.12))
    img.paste(SKY, (0, 0), glow)
    draw_tooth(img, S / 2, S / 2 + S * 0.02, S * tooth)
    out = img.convert('RGBA')
    if radius_frac:
        out.putalpha(rounded_mask(S, int(S * radius_frac)))
    return out


def foreground(tooth=0.40):
    img = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    draw_tooth(img, S / 2, S / 2 + S * 0.01, S * tooth)
    return img


def save(img, path, size):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.resize((size, size), Image.LANCZOS).save(path)


res = 'android/app/src/main/res'
dens = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}
icon = full_icon()
square = full_icon(radius_frac=0)
fg = foreground()
for name, k in dens.items():
    save(icon, f'{res}/mipmap-{name}/ic_launcher.png', int(48 * k))
    save(fg, f'{res}/mipmap-{name}/ic_launcher_foreground.png', int(108 * k))
    save(fg, f'{res}/drawable-{name}/splash_logo.png', int(160 * k))
    save(BG_SMALL.convert('RGBA'), f'{res}/mipmap-{name}/ic_launcher_background.png', int(108 * k))

save(icon, 'web/favicon.png', 64)
save(icon, 'web/icons/Icon-192.png', 192)
save(icon, 'web/icons/Icon-512.png', 512)
maskable = full_icon(radius_frac=0, tooth=0.48)
save(maskable, 'web/icons/Icon-maskable-192.png', 192)
save(maskable, 'web/icons/Icon-maskable-512.png', 512)
save(icon, 'docs/app_icon.png', 512)
print('icons written')
