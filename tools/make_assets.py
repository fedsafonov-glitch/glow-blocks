import os
import random

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
OUT = os.path.join(ROOT, "assets")
FONT = os.path.join(OUT, "fonts", "Fredoka.ttf")

SKINS = {
    "amber": {
        "bg": (196, 71, 38),
        "empty": (89, 24, 14),
        "blocks": [(255, 150, 20), (255, 170, 44), (236, 124, 10), (255, 190, 78), (255, 210, 130), (218, 104, 8)],
    },
    "ocean": {
        "bg": (16, 108, 140),
        "empty": (6, 47, 68),
        "blocks": [(52, 184, 224), (82, 210, 238), (30, 148, 190), (128, 230, 246), (160, 236, 250), (16, 112, 158)],
    },
    "berry": {
        "bg": (150, 36, 92),
        "empty": (71, 14, 47),
        "blocks": [(240, 82, 144), (250, 122, 180), (200, 64, 174), (168, 92, 224), (252, 160, 198), (112, 60, 202)],
    },
    "mint": {
        "bg": (26, 118, 88),
        "empty": (9, 54, 40),
        "blocks": [(52, 200, 144), (90, 224, 170), (26, 158, 114), (140, 235, 186), (176, 246, 204), (18, 128, 90)],
    },
    "gold": {
        "bg": (78, 54, 22),
        "empty": (40, 27, 10),
        "blocks": [(244, 190, 64), (255, 216, 108), (214, 158, 40), (255, 230, 154), (255, 242, 196), (202, 140, 30)],
    },
    "lavender": {
        "bg": (94, 60, 142),
        "empty": (47, 29, 80),
        "blocks": [(168, 128, 242), (198, 158, 255), (136, 96, 216), (220, 188, 255), (234, 210, 255), (112, 82, 194)],
    },
    "classic": {
        "bg": (45, 72, 130),
        "empty": (26, 38, 75),
        "blocks": [(45, 184, 230), (242, 140, 42), (156, 101, 236), (248, 196, 62), (76, 192, 104), (234, 74, 84)],
    },
}


def smoothstep(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0 + 1e-9), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def rounded_sdf(X, Y, cx, cy, hw, hh, r):
    qx = np.abs(X - cx) - (hw - r)
    qy = np.abs(Y - cy) - (hh - r)
    return (
        np.sqrt(np.maximum(qx, 0.0) ** 2 + np.maximum(qy, 0.0) ** 2)
        + np.minimum(np.maximum(qx, qy), 0.0)
        - r
    )


def make_tile(w, h, color, radius_ratio, pad_ratio=0.045, gloss=True, alpha=1.0):
    ss = 3 if max(w, h) <= 160 else 2
    W, H = w * ss, h * ss
    xs = np.arange(W, dtype=np.float32)[None, :] + 0.5
    ys = np.arange(H, dtype=np.float32)[:, None] + 0.5
    X = np.broadcast_to(xs, (H, W)).copy()
    Y = np.broadcast_to(ys, (H, W)).copy()
    m = float(min(W, H))
    pad = pad_ratio * m
    hw, hh = W / 2.0 - pad, H / 2.0 - pad
    cx, cy = W / 2.0, H / 2.0
    r = min(radius_ratio * m, min(hw, hh))
    d = rounded_sdf(X, Y, cx, cy, hw, hh, r)
    inside = smoothstep(1.0, -1.0, d)

    c = np.array(color, dtype=np.float32) / 255.0
    top = np.clip(c * 1.16 + 0.02, 0.0, 1.0)
    bot = c * 0.80
    t = np.clip((Y - pad) / (H - 2.0 * pad), 0.0, 1.0)
    rgb = top[None, None, :] * (1.0 - t[..., None]) + bot[None, None, :] * t[..., None]

    ring_w = 0.075 * m
    ring = inside * smoothstep(-ring_w - 1.0, -ring_w + 1.0, d)
    face = np.clip(inside - ring, 0.0, 1.0)
    shade = np.clip(
        ((X - cx) / (hw + 1e-3) + (Y - cy) / (hh + 1e-3)) / 2.0, -1.0, 1.0
    )
    light_a = np.clip(-shade, 0.0, 1.0) * ring * 0.62
    dark_a = np.clip(shade, 0.0, 1.0) * ring * 0.58
    light_a += face * 0.06 * (1.0 - t)
    dark_a += face * 0.06 * t

    if gloss:
        u = np.clip((X - pad) / (W - 2.0 * pad), 0.0, 1.0)
        v = np.clip((Y - pad) / (H - 2.0 * pad), 0.0, 1.0)
        gl = np.exp(-(((u - 0.30) / 0.30) ** 2 + ((v - 0.20) / 0.09) ** 2) * 1.5)
        light_a += face * gl * 0.20
        gl2 = np.exp(-(((u - 0.62) / 0.16) ** 2 + ((v - 0.10) / 0.035) ** 2) * 1.5)
        light_a += face * gl2 * 0.16

    dark_a += inside * smoothstep(-3.5, 0.0, d) * 0.36
    rgb = rgb * (1.0 - dark_a[..., None]) + np.array([0.14, 0.04, 0.02])[None, None, :] * dark_a[..., None]
    rgb = rgb * (1.0 - light_a[..., None]) + 1.0 * light_a[..., None]

    d_sh = rounded_sdf(X, Y, cx, cy + 0.035 * m, hw, hh, r)
    sh_a = np.clip(1.0 - d_sh / (0.045 * m), 0.0, 1.0) * (1.0 - inside) * 0.38
    a = inside + sh_a * (1.0 - inside)
    rgb_out = (rgb * inside[..., None]) / np.maximum(a, 1e-6)[..., None]
    out = np.concatenate(
        [np.clip(rgb_out, 0.0, 1.0), np.clip(a * alpha, 0.0, 1.0)[..., None]], axis=2
    )
    img = Image.fromarray((out * 255.0).astype(np.uint8), "RGBA")
    return img.resize((w, h), Image.LANCZOS)


def make_empty(color, size=128):
    ss = 3
    W = size * ss
    H = W
    xs = np.arange(W, dtype=np.float32)[None, :] + 0.5
    ys = np.arange(W, dtype=np.float32)[:, None] + 0.5
    X = np.broadcast_to(xs, (W, W)).copy()
    Y = np.broadcast_to(ys, (W, W)).copy()
    pad = 0.045 * W
    hw = hh = W / 2.0 - pad
    r = 0.22 * W
    d = rounded_sdf(X, Y, W / 2.0, W / 2.0, hw, hh, r)
    inside = smoothstep(1.0, -1.0, d)
    c = np.array(color, dtype=np.float32) / 255.0
    t = np.clip((Y - pad) / (W - 2.0 * pad), 0.0, 1.0)
    rgb = c[None, None, :] * (0.97 + 0.03 * t[..., None])
    shadow = inside * np.clip(1.0 - t / 0.55, 0.0, 1.0) * 0.06
    rgb = rgb * (1.0 - shadow[..., None])
    lift = inside * np.clip((X - W * 0.36) / (W * 0.64), 0.0, 1.0) * np.clip(
        (Y - H * 0.36) / (H * 0.64), 0.0, 1.0
    )
    rgb = rgb * (1.0 - lift[..., None] * 0.05) + 0.55 * lift[..., None] * 0.05
    out = np.concatenate(
        [np.clip(rgb, 0.0, 1.0), (inside * 0.50)[..., None]], axis=2
    )
    img = Image.fromarray((out * 255.0).astype(np.uint8), "RGBA")
    return img.resize((size, size), Image.LANCZOS)


def gradient_image(w, h, top, bottom):
    c_top = np.array(top, dtype=np.float32) / 255.0
    c_bot = np.array(bottom, dtype=np.float32) / 255.0
    t = np.linspace(0.0, 1.0, h, dtype=np.float32)[:, None, None]
    rgb = c_top[None, None, :] * (1.0 - t) + c_bot[None, None, :] * t
    rgb = np.broadcast_to(rgb, (h, w, 3))
    return Image.fromarray((np.clip(rgb, 0, 1) * 255).astype(np.uint8), "RGB")


def save(img, *parts):
    path = os.path.join(OUT, *parts)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path)


def make_buttons():
    specs = {
        "green": (94, 191, 46),
        "orange": (240, 138, 42),
        "dark": (96, 40, 26),
        "blue": (44, 127, 184),
        "pink": (214, 74, 122),
        "red": (190, 42, 40),
    }
    for name, color in specs.items():
        save(make_tile(512, 160, color, 0.42, 0.05), "ui", "button_%s.png" % name)
        save(make_tile(128, 128, color, 0.22, 0.045), "ui", "tile_%s.png" % name)


def make_blocks():
    for sid, spec in SKINS.items():
        for i, color in enumerate(spec["blocks"]):
            save(make_tile(128, 128, color, 0.20, 0.045), "blocks", "%s_%d.png" % (sid, i))
        save(make_empty(spec["empty"]), "blocks", "%s_empty.png" % sid)


def draw_shape_mask(size, draw_fn, ss=4):
    S = size * ss
    mask = Image.new("L", (S, S), 0)
    draw_fn(ImageDraw.Draw(mask), S)
    return mask.resize((size, size), Image.LANCZOS)


def heart_mask(S, grow=0.0):
    m = Image.new("L", (S, S), 0)
    dr = ImageDraw.Draw(m)
    r = S * (0.205 + grow)
    cy = S * 0.37
    dr.ellipse((S * 0.34 - r, cy - r, S * 0.34 + r, cy + r), fill=255)
    dr.ellipse((S * 0.66 - r, cy - r, S * 0.66 + r, cy + r), fill=255)
    pts = [
        (S * (0.16 - grow), S * (0.46 - grow * 0.4)),
        (S * (0.84 + grow), S * (0.46 - grow * 0.4)),
        (S * 0.5, S * (0.90 + grow * 0.4)),
    ]
    dr.polygon(pts, fill=255)
    return m


def make_heart(size, empty=False):
    S = size * 4
    mask = heart_mask(S).resize((size, size), Image.LANCZOS)
    out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    outer = heart_mask(S, 0.018).resize((size, size), Image.LANCZOS)
    if not empty:
        shadow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        sh_mask = Image.new("L", (size, size), 0)
        sh_mask.paste(outer, (0, 4))
        sh_mask = sh_mask.filter(ImageFilter.GaussianBlur(4))
        dark = Image.new("RGBA", (size, size), (40, 8, 6, 110))
        shadow.paste(dark, (0, 0), sh_mask)
        out = Image.alpha_composite(out, shadow)
        fill = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        fill.paste((90, 16, 12, 255), (0, 0), outer)
        out = Image.alpha_composite(out, fill)
        grad = gradient_image(size, size, (255, 110, 122), (214, 34, 58)).convert("RGBA")
        out.paste(grad, (0, 0), mask)
        hl = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        hd = ImageDraw.Draw(hl)
        hd.ellipse((size * 0.34, size * 0.24, size * 0.55, size * 0.40), fill=(255, 255, 255, 70))
        hl = hl.filter(ImageFilter.GaussianBlur(3))
        clip = Image.new("L", (size, size), 0)
        clip.paste(hl.split()[3], (0, 0), mask)
        hl.putalpha(clip)
        out = Image.alpha_composite(out, hl)
    else:
        fill = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        fill.paste((60, 18, 12, 120), (0, 0), outer)
        out = Image.alpha_composite(out, fill)
        fill2 = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        fill2.paste((30, 8, 6, 90), (0, 0), mask)
        out = Image.alpha_composite(out, fill2)
        edge = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        em = ImageChops.subtract(outer, mask)
        edge.paste((255, 235, 220, 120), (0, 0), em)
        out = Image.alpha_composite(out, edge)
    return out


def make_crown(size):
    S = size * 4
    pts = [
        (0.10, 0.80), (0.05, 0.34), (0.27, 0.54), (0.41, 0.18),
        (0.50, 0.40), (0.59, 0.18), (0.73, 0.54), (0.95, 0.34), (0.90, 0.80),
    ]
    pts_px = [(p[0] * S, p[1] * S) for p in pts]

    def draw_base(dr, W):
        dr.polygon([(x, y) for x, y in pts_px], fill=255)
        dr.rounded_rectangle(
            (S * 0.12, S * 0.76, S * 0.88, S * 0.92), radius=int(S * 0.05), fill=255
        )

    mask = draw_shape_mask(size, draw_base)

    def draw_outer(dr, W):
        dr.polygon([(x, y) for x, y in pts_px], fill=255, outline=255)
        dr.line(pts_px + [pts_px[0]], fill=255, width=int(S * 0.07), joint="curve")
        dr.rounded_rectangle(
            (S * 0.10, S * 0.74, S * 0.90, S * 0.94),
            radius=int(S * 0.07),
            fill=255,
        )

    outer = draw_shape_mask(size, draw_outer)
    out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    shadow = Image.new("L", (size, size), 0)
    shadow.paste(outer, (0, 4))
    shadow = shadow.filter(ImageFilter.GaussianBlur(4))
    sh = Image.new("RGBA", (size, size), (60, 16, 8, 120))
    sh.putalpha(shadow)
    out = Image.alpha_composite(out, sh)
    edge = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    edge.paste((120, 62, 10, 255), (0, 0), outer)
    out = Image.alpha_composite(out, edge)
    grad = gradient_image(size, size, (255, 236, 150), (232, 168, 42)).convert("RGBA")
    out.paste(grad, (0, 0), mask)
    draw = ImageDraw.Draw(out)
    for jx, jy, col in [
        (0.41, 0.30, (230, 60, 70)), (0.59, 0.30, (70, 180, 230)),
        (0.50, 0.53, (245, 245, 250)),
    ]:
        rr = size * 0.045
        draw.ellipse(
            (jx * size - rr, jy * size - rr, jx * size + rr, jy * size + rr), fill=col
        )
    return out


def make_gear(size):
    S = size * 4
    teeth = 8
    pts = []
    for i in range(teeth * 4):
        a = 2 * np.pi * i / (teeth * 4) - np.pi / 2
        phase = i % 4
        rad = 0.44 if phase in (1, 2) else 0.34
        if phase == 0:
            rad = 0.35
        pts.append((S * 0.5 + np.cos(a) * S * rad, S * 0.5 + np.sin(a) * S * rad))

    def draw_mask(dr, W):
        dr.polygon(pts, fill=255)

    outer = draw_shape_mask(size, draw_mask)
    inner = draw_shape_mask(size, draw_mask)
    hole = Image.new("L", (size, size), 0)
    hd = ImageDraw.Draw(hole)
    hd.ellipse((size * 0.39, size * 0.39, size * 0.61, size * 0.61), fill=255)
    mask = ImageChops.subtract(inner, hole)
    out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    edge = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    edge.paste((90, 46, 12, 230), (0, 0), outer)
    out = Image.alpha_composite(out, edge)
    grad = gradient_image(size, size, (255, 246, 220), (240, 208, 160)).convert("RGBA")
    out.paste(grad, (0, 0), mask)
    return out


def make_diamond(size):
    def draw_mask(dr, S):
        dr.polygon(
            [(S * 0.5, S * 0.06), (S * 0.94, S * 0.5), (S * 0.5, S * 0.94), (S * 0.06, S * 0.5)],
            fill=255,
        )

    mask = draw_shape_mask(size, draw_mask)
    out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    grad = gradient_image(size, size, (220, 255, 160), (110, 200, 72)).convert("RGBA")
    out.paste(grad, (0, 0), mask)
    inner = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    idr = ImageDraw.Draw(inner)
    idr.polygon(
        [
            (size * 0.5, size * 0.20), (size * 0.80, size * 0.5),
            (size * 0.5, size * 0.80), (size * 0.20, size * 0.5),
        ],
        fill=(255, 255, 255, 45),
    )
    out = Image.alpha_composite(out, inner)
    return out


def make_spark(size=64):
    S = size
    xs = np.arange(S, dtype=np.float32)[None, :] + 0.5
    ys = np.arange(S, dtype=np.float32)[:, None] + 0.5
    X = np.broadcast_to(xs, (S, S))
    Y = np.broadcast_to(ys, (S, S))
    r = np.sqrt((X - S / 2) ** 2 + (Y - S / 2) ** 2) / (S / 2)
    a = np.clip(np.exp(-(r * 2.4) ** 2) - 0.02, 0, 1)
    out = np.ones((S, S, 4), dtype=np.float32)
    out[..., 3] = a
    return Image.fromarray((out * 255).astype(np.uint8), "RGBA")


def make_logo():
    W, H = 1000, 460
    SS = 2
    canvas = Image.new("RGBA", (W * SS, H * SS), (0, 0, 0, 0))
    font = ImageFont.truetype(FONT, 232 * SS)
    try:
        axes = font.get_variation_axes()
        print("Fredoka axes:", axes)
        values = []
        for ax in axes:
            name = ax.get("name", b"")
            if isinstance(name, bytes):
                name = name.decode("ascii", "ignore")
            values.append(700 if "wght" in name.lower() or "weight" in name.lower() else 100)
        font.set_variation_by_axes(values)
    except Exception as exc:  # older Pillow / missing variation support
        print("variation set skipped:", exc)

    def draw_centered(draw, text, y, stroke=0, fill=255):
        draw.text(
            (W * SS // 2, y * SS), text, font=font, anchor="mm",
            fill=fill, stroke_width=stroke, stroke_fill=fill,
        )

    mask = Image.new("L", canvas.size, 0)
    md = ImageDraw.Draw(mask)
    draw_centered(md, "GLOW", 150)
    draw_centered(md, "BLOCKS", 350)

    outline = Image.new("L", canvas.size, 0)
    od = ImageDraw.Draw(outline)
    draw_centered(od, "GLOW", 150, stroke=26)
    draw_centered(od, "BLOCKS", 350, stroke=26)

    shadow = Image.new("L", canvas.size, 0)
    shadow.paste(outline, (0, 18 * SS))
    shadow = shadow.filter(ImageFilter.GaussianBlur(16))
    sh_img = Image.new("RGBA", canvas.size, (70, 16, 6, 255))
    sh_img.putalpha(shadow.point(lambda v: int(v * 0.55)))
    canvas = Image.alpha_composite(canvas, sh_img)

    edge = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    edge.paste((74, 22, 10, 255), (0, 0), outline)
    canvas = Image.alpha_composite(canvas, edge)

    grad = gradient_image(W * SS, H * SS, (255, 249, 226), (255, 196, 74)).convert("RGBA")
    lower = gradient_image(W * SS, H * SS, (255, 196, 74), (255, 150, 44)).convert("RGBA")
    blend = Image.new("L", canvas.size, 0)
    bd = ImageDraw.Draw(blend)
    bd.rectangle((0, int(H * SS * 0.62), W * SS, H * SS), fill=255)
    blend = blend.filter(ImageFilter.GaussianBlur(30))
    grad = Image.composite(lower, grad, blend)
    canvas.paste(grad, (0, 0), mask)
    return canvas.resize((W, H), Image.LANCZOS)

def _hsv_to_rgb(h, s, v):
    h = np.mod(h, 1.0)
    i = np.floor(h * 6.0).astype(np.int32)
    f = h * 6.0 - i
    p = v * (1.0 - s)
    q = v * (1.0 - f * s)
    t = v * (1.0 - (1.0 - f) * s)
    idx = i % 6
    r = np.choose(idx, [v, q, p, p, t, v])
    g = np.choose(idx, [t, v, v, q, p, p])
    b = np.choose(idx, [p, p, t, v, v, q])
    return np.stack([r, g, b], axis=-1)

def make_app_icon():
    final = 512
    ss = 2
    W = final * ss
    yy, xx = np.mgrid[0:W, 0:W].astype(np.float32)
    d = rounded_sdf(xx, yy, W / 2.0, W / 2.0, W / 2.0 - 0.045 * W, W / 2.0 - 0.045 * W, 0.18 * W)
    inside = smoothstep(1.5, -1.5, d)
    t = np.clip((yy / W - 0.05) / 0.90, 0.0, 1.0)
    top = np.array([0.17, 0.30, 0.58], dtype=np.float32)
    bot = np.array([0.06, 0.10, 0.22], dtype=np.float32)
    rgb = top[None, None, :] * (1.0 - t[..., None]) + bot[None, None, :] * t[..., None]
    dx = xx - W * 0.5
    dy = yy - W * 0.5
    r = np.sqrt(dx * dx + dy * dy) / float(W)
    hue = (np.arctan2(dy, dx) / (2.0 * np.pi) + 0.65) % 1.0
    rb = _hsv_to_rgb(hue, 0.85, 1.0)
    aura = np.exp(-((r - 0.36) / 0.065) ** 2) * 0.95 + np.exp(-((r - 0.33) / 0.17) ** 2) * 0.20
    aura = np.clip(aura, 0.0, 1.0) * inside
    rgb = rgb * (1.0 - aura[..., None]) + rb * aura[..., None]
    out = np.concatenate([np.clip(rgb, 0.0, 1.0), inside[..., None]], axis=2)
    img = Image.fromarray((out * 255.0).astype(np.uint8), "RGBA").resize((final, final), Image.LANCZOS)
    block = 150
    gap = 12
    start = (final - (block * 2 + gap)) // 2
    colors = [(45, 184, 230), (242, 140, 42), (156, 101, 236), (248, 196, 62)]
    positions = [(start, start), (start + block + gap, start), (start, start + block + gap), (start + block + gap, start + block + gap)]
    for (px, py), color in zip(positions, colors):
        tile = make_tile(block * ss, block * ss, color, 0.22, 0.045).resize((block, block), Image.LANCZOS)
        img.alpha_composite(tile, (px, py))
    save(img, "icon.png")
    img.save(os.path.join(OUT, "icon.ico"), sizes=[(16, 16), (24, 24), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)])


if __name__ == "__main__":
    make_blocks()
    make_buttons()
    save(make_tile(128, 128, (255, 255, 255), 0.20, 0.045), "ui", "block_white.png")
    save(make_heart(256, empty=False), "ui", "heart.png")
    save(make_heart(256, empty=True), "ui", "heart_empty.png")
    save(make_crown(256), "ui", "crown.png")
    save(make_gear(256), "ui", "gear.png")
    save(make_diamond(256), "ui", "diamond.png")
    save(make_spark(64), "ui", "spark.png")
    save(make_logo(), "ui", "logo.png")
    make_app_icon()
    print("assets written to", OUT)
