"""Generates Play Store listing graphics for VITALX.

Outputs:
  store/play/feature-graphic-1024x500.png  (required by Play Console)
  docs/feature-graphic.png                 (same image for the landing page)

If a home-screen screenshot exists at store/play/screenshots/01-home.png it is
framed inside a phone mock-up on the right side; otherwise the app icon is
used as the hero visual.

Requires Pillow (`pip install pillow`). Run from the repository root:
    python tool/make_store_assets.py
"""

from __future__ import annotations

import math
import os

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FONTS = os.path.join(ROOT, "assets", "fonts")
OUT = os.path.join(ROOT, "store", "play")
SCREENSHOT_CANDIDATES = [
    os.path.join(OUT, "screenshots", "01-home.png"),
    os.path.join(OUT, "screenshots", "home.png"),
    os.path.join(ROOT, "docs", "screenshot-home.png"),
]
ICON = os.path.join(OUT, "icon-512.png")

W, H = 1024, 500
BG = (8, 9, 13)
BG_ALT = (16, 18, 24)
LIME = (198, 255, 77)
LIME_BRIGHT = (226, 255, 143)
LIME_DEEP = (155, 224, 31)
TEXT = (244, 246, 239)
TEXT_2 = (182, 188, 203)
INK = (10, 15, 3)
CYAN = (92, 225, 255)


def font(name: str, size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(os.path.join(FONTS, name), size)


def tracked_text(draw: ImageDraw.ImageDraw, xy, text: str, fnt, fill, tracking: float = 0.0) -> float:
    """Draws text with extra letter spacing and returns the final x position."""
    x, y = xy
    for ch in text:
        draw.text((x, y), ch, font=fnt, fill=fill)
        x += draw.textlength(ch, font=fnt) + tracking
    return x


def add_glow(base: Image.Image) -> Image.Image:
    glow = Image.new("RGB", (W, H), (0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse((640, -200, 1240, 420), fill=(64, 92, 24))
    gd.ellipse((-200, 320, 380, 800), fill=(8, 36, 46))
    glow = glow.filter(ImageFilter.GaussianBlur(130))
    out = Image.new("RGB", (W, H), BG)
    base_px = base.load()
    glow_px = glow.load()
    out_px = out.load()
    for y in range(H):
        for x in range(W):
            b = base_px[x, y]
            g = glow_px[x, y]
            out_px[x, y] = (min(255, b[0] + g[0]), min(255, b[1] + g[1]), min(255, b[2] + g[2]))
    return out


def add_grid_and_rings(img: Image.Image) -> None:
    overlay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    # Faint dot grid on the left side.
    for y in range(70, H - 40, 34):
        for x in range(60, 620, 34):
            d.ellipse((x - 1, y - 1, x + 1, y + 1), fill=(255, 255, 255, 14))
    # Concentric rings behind the hero visual.
    cx, cy = 806, 250
    for r, a in ((210, 30), (168, 22), (126, 16)):
        d.ellipse((cx - r, cy - r, cx + r, cy + r), outline=(198, 255, 77, a), width=2)
    # Lime corner bracket marks.
    d.line((40, 34, 76, 34), fill=(198, 255, 77, 190), width=3)
    d.line((40, 34, 40, 70), fill=(198, 255, 77, 190), width=3)
    d.line((W - 40, H - 34, W - 76, H - 34), fill=(198, 255, 77, 190), width=3)
    d.line((W - 40, H - 34, W - 40, H - 70), fill=(198, 255, 77, 190), width=3)
    img.paste(Image.alpha_composite(img.convert("RGBA"), overlay).convert("RGB"))


def draw_mark(img: Image.Image, x: int, y: int, size: int) -> None:
    """Draws the rounded lime VITALX mark with the 'V' glyph."""
    scale = 3
    s = size * scale
    layer = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    # Glow shadow.
    shadow = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.rounded_rectangle((s * 0.08, s * 0.12, s * 0.92, s * 0.96), radius=s * 0.22, fill=(198, 255, 77, 150))
    shadow = shadow.filter(ImageFilter.GaussianBlur(s * 0.07))
    layer = Image.alpha_composite(layer, shadow)
    d = ImageDraw.Draw(layer)

    pad = s * 0.06
    rect = (pad, pad, s - pad, s - pad)
    radius = s * 0.26
    # Gradient fill clipped to a rounded rectangle.
    grad = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    gp = grad.load()
    for yy in range(s):
        for xx in range(s):
            t = (xx + yy) / (2 * s)
            if t < 0.5:
                u = t * 2
                c = tuple(int(LIME_BRIGHT[i] + (LIME[i] - LIME_BRIGHT[i]) * u) for i in range(3))
            else:
                u = (t - 0.5) * 2
                c = tuple(int(LIME[i] + (LIME_DEEP[i] - LIME[i]) * u) for i in range(3))
            gp[xx, yy] = (c[0], c[1], c[2], 255)
    mask = Image.new("L", (s, s), 0)
    ImageDraw.Draw(mask).rounded_rectangle(rect, radius=radius, fill=255)
    layer.paste(grad, (0, 0), mask)
    d = ImageDraw.Draw(layer)
    # Inner highlight ring.
    inset = s * 0.115
    d.rounded_rectangle((inset, inset, s - inset, s - inset), radius=s * 0.19, outline=(255, 255, 255, 96), width=max(2, int(s * 0.008)))
    # 'V' glyph as a thick chevron.
    vw = s * 0.058
    p0 = (s * 0.30, s * 0.31)
    p1 = (s * 0.50, s * 0.67)
    p2 = (s * 0.70, s * 0.31)
    d.line((p0, p1, p2), fill=INK + (255,), width=int(vw * 2), joint="curve")
    for p in (p0, p1, p2):
        d.ellipse((p[0] - vw, p[1] - vw, p[0] + vw, p[1] + vw), fill=INK + (255,))
    # Spark dot.
    sx, sy, sr = s * 0.735, s * 0.235, s * 0.032
    d.ellipse((sx - sr, sy - sr, sx + sr, sy + sr), fill=INK + (255,))

    layer = layer.resize((size, size), Image.LANCZOS)
    img.paste(layer, (x, y), layer)


def paste_phone(img: Image.Image, screenshot_path: str) -> None:
    shot = Image.open(screenshot_path).convert("RGB")
    sw, sh = shot.size
    target_h = 398
    target_w = int(sw * target_h / sh)
    shot = shot.resize((target_w, target_h), Image.LANCZOS)

    pad = 9
    frame_pad_outer = 5
    radius = 34
    fw, fh = target_w + pad * 2, target_h + pad * 2
    ow, oh = fw + frame_pad_outer * 2, fh + frame_pad_outer * 2

    scale = 2
    phone = Image.new("RGBA", (ow * scale, oh * scale), (0, 0, 0, 0))
    d = ImageDraw.Draw(phone)
    d.rounded_rectangle(
        (0, 0, ow * scale - 1, oh * scale - 1),
        radius=(radius + frame_pad_outer) * scale,
        fill=(24, 28, 40, 255),
        outline=(255, 255, 255, 42),
        width=scale * 2,
    )
    # Screen with rounded mask.
    screen = Image.new("RGBA", (target_w * scale, target_h * scale), (0, 0, 0, 0))
    sm = Image.new("L", (target_w * scale, target_h * scale), 0)
    ImageDraw.Draw(sm).rounded_rectangle(
        (0, 0, target_w * scale - 1, target_h * scale - 1), radius=radius * scale, fill=255
    )
    screen.paste(shot.resize((target_w * scale, target_h * scale), Image.LANCZOS), (0, 0))
    px, py = (frame_pad_outer + pad) * scale, (frame_pad_outer + pad) * scale
    phone.paste(screen, (px, py), sm)
    phone = phone.resize((ow, oh), Image.LANCZOS)

    # Soft drop shadow.
    shadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    x, y = 806 - ow // 2, 250 - oh // 2
    sd.rounded_rectangle((x + 6, y + 18, x + ow + 6, y + oh + 18), radius=radius + 12, fill=(0, 0, 0, 170))
    shadow = shadow.filter(ImageFilter.GaussianBlur(22))
    img.paste(Image.alpha_composite(img.convert("RGBA"), shadow).convert("RGB"))
    img.paste(phone, (x, y), phone)


def draw_pill(img: Image.Image, x: int, y: int, label: str, fg, bg, border, fnt) -> int:
    d = ImageDraw.Draw(img)
    tw = d.textlength(label, font=fnt)
    w = int(tw + 30)
    h = 34
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ld = ImageDraw.Draw(layer)
    ld.rounded_rectangle((x, y, x + w, y + h), radius=17, fill=bg, outline=border, width=1)
    img.paste(Image.alpha_composite(img.convert("RGBA"), layer).convert("RGB"))
    ImageDraw.Draw(img).text((x + 15, y + 8), label, font=fnt, fill=fg)
    return x + w + 10


def main() -> None:
    base = Image.new("RGB", (W, H), BG)
    # Vertical gradient.
    px = base.load()
    for y in range(H):
        t = y / (H - 1)
        c = tuple(int(BG[i] + (BG_ALT[i] - BG[i]) * t * 0.75) for i in range(3))
        for x in range(W):
            px[x, y] = c
    img = add_glow(base)
    add_grid_and_rings(img)

    # Left column: brand mark + wordmark.
    draw_mark(img, 58, 62, 54)
    d = ImageDraw.Draw(img)
    d.text((124, 62), "VITALX", font=font("Sora-800.ttf", 36), fill=TEXT)

    # Headline.
    f_head = font("Sora-800.ttf", 50)
    d.text((58, 142), "TRAIN WITH INTENT.", font=f_head, fill=TEXT)
    d.text((58, 200), "TRACK YOUR", font=f_head, fill=TEXT)
    end_x = tracked_text(d, (58, 258), "EVOLUTION.", f_head, LIME, tracking=1.0)
    # Lime underline accent.
    d.rounded_rectangle((58, 326, 58 + 96, 333), radius=4, fill=LIME)

    d.text(
        (58, 348),
        "Guided exercise demos, written steps and video\n"
        "tutorials — plus offline workout tracking.",
        font=font("Manrope-500.ttf", 17),
        fill=TEXT_2,
        spacing=6,
    )

    # Feature pills.
    f_pill = font("Manrope-700.ttf", 13)
    x = 58
    y = 428
    x = draw_pill(img, x, y, "28 guided demos", TEXT, (20, 24, 35, 235), (255, 255, 255, 30), f_pill)
    x = draw_pill(img, x, y, "62 exercises", TEXT, (20, 24, 35, 235), (255, 255, 255, 30), f_pill)
    draw_pill(img, x, y, "100% offline", INK, (198, 255, 77, 255), (198, 255, 77, 255), f_pill)

    # Right side hero visual: phone mock-up when a real screenshot exists.
    screenshot = next((p for p in SCREENSHOT_CANDIDATES if os.path.exists(p)), None)
    if screenshot is not None:
        paste_phone(img, screenshot)
    else:
        draw_mark(img, 806 - 110, 250 - 110, 220)

    os.makedirs(OUT, exist_ok=True)
    out_path = os.path.join(OUT, "feature-graphic-1024x500.png")
    img.save(out_path, "PNG", optimize=True)
    docs_path = os.path.join(ROOT, "docs", "feature-graphic.png")
    os.makedirs(os.path.dirname(docs_path), exist_ok=True)
    img.save(docs_path, "PNG", optimize=True)
    print("wrote", os.path.relpath(out_path, ROOT), img.size)


if __name__ == "__main__":
    main()
