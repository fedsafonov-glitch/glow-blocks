"""Generate gem, gold-bar and cannon icons for the tasks mode.

Run from the project root:
    python tools/make_items.py
"""
from __future__ import annotations

import math
import os

from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets", "ui")
SS = 4


def rgba(color, alpha=255):
    return color if len(color) == 4 else (*color, alpha)


def scaled(points, factor):
    return [(x * factor, y * factor) for x, y in points]


def save_icon(img, size, name):
    img = img.resize(size, Image.LANCZOS)
    path = os.path.join(OUT, name)
    img.save(path)
    return path


def shade(color, factor):
    return tuple(max(0, min(255, round(c * factor))) for c in color[:3])


def draw_gem(palette):
    base, light, dark, edge = palette
    w = 128 * SS
    h = 128 * SS
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    s = SS
    outer = [(24, 44), (46, 16), (82, 16), (104, 44), (64, 116)]
    d.polygon(scaled(outer, s), fill=rgba(dark))
    # The crown and pavilion facets.
    d.polygon(scaled([(46, 16), (82, 16), (64, 44)], s), fill=rgba(light))
    d.polygon(scaled([(24, 44), (46, 16), (64, 44)], s), fill=rgba(base))
    d.polygon(scaled([(82, 16), (104, 44), (64, 44)], s), fill=rgba(shade(base, 1.1)))
    d.polygon(scaled([(24, 44), (64, 44), (64, 116)], s), fill=rgba(base))
    d.polygon(scaled([(104, 44), (64, 44), (64, 116)], s), fill=rgba(dark))
    d.polygon(scaled([(46, 16), (64, 12), (82, 16), (64, 44)], s), fill=rgba(shade(light, 1.12)))
    d.polygon(scaled([(52, 44), (64, 44), (64, 92)], s), fill=rgba(shade(base, 1.12)))
    d.polygon(scaled([(76, 44), (64, 44), (64, 92)], s), fill=rgba(shade(dark, 0.85)))
    # White glints.
    d.line(scaled([(35, 34), (48, 25)], s), fill=(255, 255, 255, 210), width=3 * s)
    d.line(scaled([(38, 49), (50, 49)], s), fill=(255, 255, 255, 110), width=2 * s)
    d.line(scaled([(58, 55), (58, 79)], s), fill=(255, 255, 255, 110), width=2 * s)
    # Dark outline around the silhouette.
    d.line(scaled(outer + [outer[0]], s), fill=rgba(edge), width=5 * s, joint="curve")
    # Sparkle at the top-left.
    spark = [(39, 8), (41, 16), (49, 18), (41, 20), (39, 28), (37, 20), (29, 18), (37, 16)]
    d.polygon(scaled(spark, s), fill=(255, 255, 255, 235))
    return img


def draw_gold_bar():
    w = 128 * SS
    h = 128 * SS
    s = SS
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    edge = (76, 45, 8)
    top = [(30, 34), (96, 34), (112, 64), (14, 64)]
    front = [(14, 64), (112, 64), (100, 106), (28, 106)]
    side = [(96, 34), (112, 64), (100, 106), (88, 82)]
    d.polygon(scaled(front, s), fill=(225, 164, 28, 255))
    d.polygon(scaled(side, s), fill=(168, 103, 11, 255))
    d.polygon(scaled(top, s), fill=(255, 211, 74, 255))
    d.polygon(scaled([(30, 34), (96, 34), (86, 43), (25, 43)], s), fill=(255, 240, 154, 255))
    d.polygon(scaled([(22, 68), (104, 68), (99, 82), (27, 82)], s), fill=(255, 194, 56, 255))
    d.line(scaled([(38, 45), (84, 45)], s), fill=(255, 255, 220, 150), width=3 * s)
    d.line(scaled([(34, 72), (88, 72)], s), fill=(255, 245, 190, 160), width=2 * s)
    d.line(scaled([(30, 90), (94, 90)], s), fill=(190, 118, 15, 180), width=2 * s)
    outer = [(30, 34), (96, 34), (112, 64), (100, 106), (28, 106), (14, 64)]
    d.line(scaled(outer + [outer[0]], s), fill=rgba(edge), width=5 * s, joint="curve")
    # Small glint.
    d.polygon(scaled([(66, 18), (70, 28), (80, 30), (70, 32), (66, 42), (62, 32), (52, 30), (62, 28)], s), fill=(255, 255, 255, 230))
    return img


def draw_cannon():
    w = 256 * SS
    h = 192 * SS
    s = SS
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Soft ground shadow.
    shadow = Image.new("RGBA", img.size, (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.ellipse(scaled([(24, 150), (224, 182)], s), fill=(15, 8, 4, 120))
    shadow = shadow.filter(ImageFilter.GaussianBlur(9 * s))
    img.alpha_composite(shadow)
    d = ImageDraw.Draw(img)
    # Carriage / rear body.
    d.polygon(scaled([(42, 117), (152, 103), (172, 132), (54, 152)], s), fill=(96, 55, 24, 255))
    d.polygon(scaled([(42, 117), (152, 103), (157, 113), (48, 129)], s), fill=(148, 91, 38, 255))
    d.line(scaled([(42, 117), (152, 103), (172, 132), (54, 152), (42, 117)], s), fill=(44, 23, 10, 255), width=5 * s, joint="curve")
    # Barrel.
    barrel = [(58, 100), (202, 40), (213, 65), (72, 130)]
    d.polygon(scaled(barrel, s), fill=(105, 132, 150, 255))
    d.polygon(scaled([(62, 102), (201, 43), (204, 51), (65, 112)], s), fill=(182, 214, 230, 255))
    d.polygon(scaled([(68, 121), (208, 59), (213, 65), (72, 130)], s), fill=(65, 86, 105, 255))
    d.line(scaled(barrel + [barrel[0]], s), fill=(28, 39, 53, 255), width=6 * s, joint="curve")
    # Breech band and muzzle band.
    d.line(scaled([(100, 85), (111, 109)], s), fill=(49, 67, 86, 255), width=10 * s)
    d.line(scaled([(102, 84), (111, 103)], s), fill=(189, 222, 238, 140), width=2 * s)
    d.line(scaled([(192, 46), (203, 71)], s), fill=(49, 67, 86, 255), width=11 * s)
    d.line(scaled([(194, 45), (202, 63)], s), fill=(220, 244, 255, 130), width=2 * s)
    # Dark muzzle opening.
    d.ellipse(scaled([(200, 43), (223, 68)], s), fill=(24, 25, 31, 255))
    d.ellipse(scaled([(205, 48), (220, 64)], s), fill=(75, 44, 22, 255))
    # Wheel.
    cx, cy, r = 82, 142, 34
    d.ellipse(scaled([(cx - r, cy - r), (cx + r, cy + r)], s), fill=(57, 32, 14, 255))
    d.ellipse(scaled([(cx - r + 5, cy - r + 5), (cx + r - 5, cy + r - 5)], s), fill=(157, 96, 38, 255))
    d.ellipse(scaled([(cx - r + 11, cy - r + 11), (cx + r - 11, cy + r - 11)], s), fill=(203, 132, 49, 255))
    for ang in range(0, 360, 45):
        rad = math.radians(ang)
        d.line(
            scaled([(cx + math.cos(rad) * 15, cy + math.sin(rad) * 15), (cx + math.cos(rad) * 30, cy + math.sin(rad) * 30)], s),
            fill=(86, 46, 16, 255),
            width=4 * s,
        )
    d.ellipse(scaled([(cx - 10, cy - 10), (cx + 10, cy + 10)], s), fill=(239, 184, 77, 255))
    d.ellipse(scaled([(cx - 4, cy - 4), (cx + 4, cy + 4)], s), fill=(91, 49, 16, 255))
    d.ellipse(scaled([(cx - r - 1, cy - r - 1), (cx + r + 1, cy + r + 1)], s), outline=(40, 21, 9, 255), width=5 * s)
    # A little spark at the muzzle.
    d.polygon(scaled([(230, 25), (234, 39), (248, 43), (234, 47), (230, 61), (226, 47), (212, 43), (226, 39)], s), fill=(255, 236, 150, 255))
    d.polygon(scaled([(230, 33), (233, 41), (241, 43), (233, 45), (230, 53), (227, 45), (219, 43), (227, 41)], s), fill=(255, 255, 235, 255))
    return img


def main():
    os.makedirs(OUT, exist_ok=True)
    palettes = {
        "gem_emerald.png": ((38, 198, 105), (139, 255, 177), (0, 112, 62), (5, 52, 32)),
        "gem_ruby.png": ((231, 38, 65), (255, 132, 153), (143, 7, 31), (56, 5, 16)),
        "gem_diamond.png": ((173, 232, 255), (255, 255, 255), (68, 151, 220), (18, 52, 86)),
    }
    for name, palette in palettes.items():
        print(save_icon(draw_gem(palette), (128, 128), name))
    print(save_icon(draw_gold_bar(), (128, 128), "gem_gold.png"))
    print(save_icon(draw_cannon(), (256, 192), "cannon.png"))


if __name__ == "__main__":
    main()
