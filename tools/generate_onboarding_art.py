"""Generate the three branded onboarding illustrations as local PNG assets.

No external image service is needed: the art is drawn procedurally so it stays
on-brand, text-free (copy comes from AppStrings) and easy to regenerate.
"""

from __future__ import annotations

import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = Path(__file__).resolve().parents[1] / "assets" / "images"
W, H = 1200, 900

EMERALD = (12, 48, 32)
DEEP = (5, 16, 11)
MID = (11, 37, 25)
GOLD = (212, 175, 55)
SAGE = (165, 198, 107)
CREAM = (255, 247, 228)


# ---------- helpers ---------------------------------------------------------

def gradient(c1, c2, c3):
    yy, xx = np.mgrid[0:H, 0:W]
    t = np.clip(xx / W * 0.42 + yy / H * 0.58, 0.0, 1.0)
    a = np.array(c1, dtype=float)
    b = np.array(c2, dtype=float)
    c = np.array(c3, dtype=float)
    first = np.clip(t * 2, 0, 1)[..., None]
    second = np.clip(t * 2 - 1, 0, 1)[..., None]
    rgb = a * (1 - first) + b * first
    rgb = rgb * (1 - second) + c * second
    return Image.fromarray(np.clip(rgb, 0, 255).astype(np.uint8)).convert("RGBA")


def glow(base, cx, cy, radius, color, strength):
    yy, xx = np.mgrid[0:H, 0:W]
    d = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2) / radius
    alpha = (np.clip(1 - d, 0, 1) ** 2.2 * strength * 255).astype(np.uint8)
    layer = np.zeros((H, W, 4), dtype=np.uint8)
    layer[:, :, :3] = color
    layer[:, :, 3] = alpha
    base.alpha_composite(Image.fromarray(layer))


def vignette(base):
    yy, xx = np.mgrid[0:H, 0:W]
    d = np.sqrt(((xx - W / 2) / (W / 2)) ** 2 + ((yy - H / 2) / (H / 2)) ** 2)
    dark = np.clip((d - 0.45) * 0.55, 0, 0.42)
    layer = np.zeros((H, W, 4), dtype=np.uint8)
    layer[:, :, :3] = DEEP
    layer[:, :, 3] = (dark * 255).astype(np.uint8)
    base.alpha_composite(Image.fromarray(layer))


def grain(base, amount=5):
    arr = np.array(base).astype(np.int16)
    noise = np.random.default_rng(7).normal(0, amount, (H, W, 1))
    arr[:, :, :3] = np.clip(arr[:, :, :3] + noise, 0, 255)
    return Image.fromarray(arr.astype(np.uint8))


def soft_shape(base, draw_fn, color, blur=0, alpha=255):
    """Draw a shape twice: blurred halo, then crisp fill."""
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    draw_fn(ImageDraw.Draw(layer), (*color, alpha))
    if blur:
        halo = layer.filter(ImageFilter.GaussianBlur(blur))
        base.alpha_composite(halo)
    base.alpha_composite(layer)


def rings(base, cx, cy, radii, color=GOLD, alpha=40, width=2):
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    for r in radii:
        d.ellipse((cx - r, cy - r, cx + r, cy + r), outline=(*color, alpha), width=width)
    base.alpha_composite(layer)


def orbit_dots(base, cx, cy, radius, count=36, color=GOLD):
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    for i in range(count):
        a = i * 2 * math.pi / count + 0.2
        x, y = cx + math.cos(a) * radius, cy + math.sin(a) * radius
        r = 5 if i % 6 == 0 else 2.5
        d.ellipse((x - r, y - r, x + r, y + r), fill=(*color, 190 if i % 6 == 0 else 95))
    base.alpha_composite(layer)


def base_canvas():
    img = gradient(DEEP, MID, EMERALD)
    glow(img, W * 0.82, H * 0.14, 520, GOLD, 0.30)
    glow(img, W * 0.12, H * 0.88, 560, SAGE, 0.22)
    rings(img, W * 0.5, H * 0.5, [300, 370, 445], alpha=26)
    vignette(img)
    return img


def heart_points(cx, cy, scale):
    pts = []
    for i in range(240):
        t = i / 240 * math.tau
        x = 16 * math.sin(t) ** 3
        y = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
        pts.append((cx + x * scale, cy - y * scale))
    return pts


def save(img, name):
    path = OUT / name
    grain(img).convert("RGB").save(path, quality=95)
    print(path)


# ---------- slide 1: giving / community ------------------------------------

def slide_giving():
    img = base_canvas()
    cx, cy = W * 0.5, H * 0.47

    def halo(d, c):
        d.ellipse((cx - 250, cy - 250, cx + 250, cy + 250), fill=c)

    soft_shape(img, halo, GOLD, blur=70)

    # Community figures around the centre.
    for i, angle in enumerate([200, 235, 305, 340, 90]):
        a = math.radians(angle)
        px = cx + math.cos(a) * 300
        py = cy + math.sin(a) * 235
        col = SAGE if i % 2 == 0 else GOLD
        soft_shape(
            img,
            lambda d, c, x=px, y=py: (
                d.ellipse((x - 26, y - 52, x + 26, y), fill=c),
                d.pieslice((x - 58, y - 8, x + 58, y + 104), 180, 360, fill=c),
            ),
            col,
            blur=8,
        )

    orbit_dots(img, cx, cy, 415, color=GOLD)

    def heart(d, c):
        d.polygon(heart_points(cx, cy + 10, 10.5), fill=c)

    soft_shape(img, heart, CREAM, blur=34)
    soft_shape(img, heart, GOLD, blur=0, alpha=235)

    def inner_heart(d, c):
        d.polygon(heart_points(cx, cy + 18, 7.2), fill=c)

    soft_shape(img, inner_heart, CREAM, blur=0)
    save(img, "onboarding_giving.png")


# ---------- slide 2: privacy / protected records ---------------------------

def slide_privacy():
    img = base_canvas()
    cx, cy = W * 0.5, H * 0.47

    # Stacked record cards behind the shield.
    for i, (dx, dy, angle) in enumerate([(-120, -30, -9), (110, -10, 8), (0, 40, 0)]):
        card = Image.new("RGBA", (300, 360), (0, 0, 0, 0))
        cd = ImageDraw.Draw(card)
        cd.rounded_rectangle((12, 12, 288, 348), radius=28, fill=(*MID, 205), outline=(*SAGE, 130), width=3)
        for row in range(5):
            y = 70 + row * 46
            cd.rounded_rectangle((46, y, 250 - (row % 3) * 34, y + 12), radius=6, fill=(*SAGE, 85))
        cd.rounded_rectangle((46, 292, 120, 312), radius=10, fill=(*GOLD, 150))
        card = card.rotate(angle, resample=Image.Resampling.BICUBIC, expand=True)
        img.alpha_composite(card, (int(cx + dx - card.width / 2), int(cy + dy - card.height / 2)))

    glow(img, cx, cy, 330, GOLD, 0.22)

    def shield(d, c):
        pts = [(cx - 165, cy - 170), (cx + 165, cy - 170)]
        for i in range(1, 25):
            t = i / 24
            x = cx + 165 - 165 * t * t
            y = cy - 170 + 380 * (t ** 0.72)
            pts.append((x, y))
        for i in range(24, 0, -1):
            t = i / 24
            x = cx - 165 + 165 * t * t
            y = cy - 170 + 380 * (t ** 0.72)
            pts.append((x, y))
        d.polygon(pts, fill=(*EMERALD, 235), outline=c, width=6)

    soft_shape(img, shield, GOLD, blur=28)
    soft_shape(img, shield, GOLD, blur=0)

    # Lock body and shackle.
    def lock(d, c):
        d.rounded_rectangle((cx - 92, cy - 10, cx + 92, cy + 118), radius=22, fill=c)
        d.arc((cx - 62, cy - 96, cx + 62, cy + 28), 180, 360, fill=c, width=18)
        d.ellipse((cx - 12, cy + 34, cx + 12, cy + 58), fill=(*DEEP, 255))
        d.rounded_rectangle((cx - 6, cy + 52, cx + 6, cy + 88), radius=6, fill=(*DEEP, 255))

    soft_shape(img, lock, CREAM, blur=20)
    soft_shape(img, lock, GOLD, blur=0)
    orbit_dots(img, cx, cy, 420, count=30, color=SAGE)
    save(img, "onboarding_privacy.png")


# ---------- slide 3: receipts / transparent impact -------------------------

def slide_impact():
    img = base_canvas()
    cx, cy = W * 0.5, H * 0.46

    glow(img, cx + 60, cy - 40, 360, GOLD, 0.26)

    # Upward impact line in the background.
    line = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ld = ImageDraw.Draw(line)
    points = [(260, 620), (400, 560), (540, 590), (690, 440), (830, 470), (950, 320)]
    ld.line(points, fill=(*SAGE, 110), width=6, joint="curve")
    for x, y in points:
        ld.ellipse((x - 9, y - 9, x + 9, y + 9), fill=(*GOLD, 210))
    img.alpha_composite(line)

    # Receipt card.
    card = Image.new("RGBA", (340, 420), (0, 0, 0, 0))
    cd = ImageDraw.Draw(card)
    cd.rounded_rectangle((14, 14, 326, 406), radius=26, fill=(*CREAM, 245))
    cd.rounded_rectangle((52, 62, 288, 78), radius=8, fill=(*EMERALD, 190))
    for row, length in enumerate([210, 180, 220, 150]):
        y = 120 + row * 48
        cd.rounded_rectangle((52, y, 52 + length, y + 14), radius=7, fill=(*EMERALD, 90))
    cd.line((70, 330, 120, 378, 250, 292), fill=(*EMERALD, 255), width=20, joint="curve")
    card = card.rotate(-6, resample=Image.Resampling.BICUBIC, expand=True)
    img.alpha_composite(card, (int(cx - card.width / 2 + 40), int(cy - card.height / 2 - 20)))

    # Plant growing from coins.
    stem = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sd = ImageDraw.Draw(stem)
    base_y = int(cy + 300)
    sd.line([(cx - 40, base_y), (cx - 20, base_y - 90), (cx + 10, base_y - 170), (cx + 34, base_y - 240)], fill=(*SAGE, 255), width=12, joint="curve")
    for ex, ey, rot in [(cx - 105, base_y - 120, -28), (cx + 95, base_y - 175, 25), (cx - 60, base_y - 215, -20)]:
        leaf = Image.new("RGBA", (150, 70), (0, 0, 0, 0))
        ld2 = ImageDraw.Draw(leaf)
        ld2.ellipse((6, 6, 144, 64), fill=(*SAGE, 240))
        leaf = leaf.rotate(rot, resample=Image.Resampling.BICUBIC, expand=True)
        stem.alpha_composite(leaf, (int(ex - leaf.width / 2), int(ey - leaf.height / 2)))
    img.alpha_composite(stem)

    # Coins.
    coin_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    cd2 = ImageDraw.Draw(coin_layer)
    for i, (x, y) in enumerate([(cx - 170, base_y + 10), (cx - 110, base_y + 34), (cx + 30, base_y + 26), (cx + 120, base_y + 4)]):
        cd2.ellipse((x - 34, y - 14, x + 34, y + 14), fill=(*GOLD, 235), outline=(*CREAM, 160), width=3)
    img.alpha_composite(coin_layer)

    orbit_dots(img, cx, cy, 430, count=30, color=GOLD)
    save(img, "onboarding_impact.png")


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    slide_giving()
    slide_privacy()
    slide_impact()
