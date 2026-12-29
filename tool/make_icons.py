"""Generates VITALX launcher icons (no external dependencies).

The mark matches the in-app VxMark: a lime gradient squircle with a bold ink
chevron "V" and a spark dot, sitting on a dark gradient tile.

Usage: python tool/make_icons.py
"""
import json
import math
import os
import struct
import zlib

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ANDROID_RES = os.path.join(ROOT, "android", "app", "src", "main", "res")
IOS_ICONS = os.path.join(ROOT, "ios", "Runner", "Assets.xcassets", "AppIcon.appiconset")


def clamp01(v):
    return 0.0 if v < 0 else (1.0 if v > 1 else v)


def smoothstep(edge0, edge1, x):
    if edge0 == edge1:
        return 0.0 if x < edge0 else 1.0
    t = clamp01((x - edge0) / (edge1 - edge0))
    return t * t * (3 - 2 * t)


def mix(a, b, t):
    return (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t)


def sd_round_rect(px, py, cx, cy, hx, hy, r):
    dx = abs(px - cx) - (hx - r)
    dy = abs(py - cy) - (hy - r)
    ax = max(dx, 0.0)
    ay = max(dy, 0.0)
    return math.hypot(ax, ay) + min(max(dx, dy), 0.0) - r


def sd_segment(px, py, ax, ay, bx, by):
    pax, pay = px - ax, py - ay
    bax, bay = bx - ax, by - ay
    denom = bax * bax + bay * bay
    h = clamp01((pax * bax + pay * bay) / denom) if denom > 0 else 0.0
    return math.hypot(pax - bax * h, pay - bay * h)


def over(dst, src):
    """src rgba over dst rgba (straight alpha)."""
    sa = src[3]
    if sa <= 0:
        return dst
    da = dst[3]
    oa = sa + da * (1 - sa)
    if oa <= 0:
        return (0.0, 0.0, 0.0, 0.0)
    return (
        (src[0] * sa + dst[0] * da * (1 - sa)) / oa,
        (src[1] * sa + dst[1] * da * (1 - sa)) / oa,
        (src[2] * sa + dst[2] * da * (1 - sa)) / oa,
        oa,
    )


LIME = (0xC6 / 255, 1.0, 0x4D / 255)
LIME_LIGHT = (0xEB / 255, 1.0, 0xB5 / 255)
LIME_DEEP = (0x9F / 255, 0xDF / 255, 0x24 / 255)
INK = (0x0A / 255, 0x0F / 255, 0x03 / 255)
BG_TOP = (0x16 / 255, 0x1A / 255, 0x27 / 255)
BG_BOTTOM = (0x08 / 255, 0x09 / 255, 0x0D / 255)


def shade(nx, ny, rounded, foreground=False):
    """Colour + alpha for a sample point in normalised [0,1] icon space.

    `foreground=True` renders the transparent adaptive-icon foreground layer:
    only the lime mark (sized for the 66/108 safe zone) and its glow.
    """
    col = (0.0, 0.0, 0.0, 0.0)

    if foreground:
        m = 0.42
        d_mark = sd_round_rect(nx, ny, 0.5, 0.5, m / 2, m / 2, m * 0.30)
        # Soft lime glow behind the mark.
        halo = (1.0 - smoothstep(0.0, 0.16, max(d_mark, 0.0))) * 0.38
        col = (LIME[0], LIME[1], LIME[2], halo)
        mark_a = 1.0 - smoothstep(-0.004, 0.004, d_mark)
        if mark_a > 0:
            gt = clamp01(((nx - (0.5 - m / 2)) + (ny - (0.5 - m / 2))) / (2 * m))
            lime = mix(LIME_LIGHT, LIME, clamp01(gt * 2)) if gt < 0.5 else mix(LIME, LIME_DEEP, clamp01((gt - 0.5) * 2))
            col = over(col, (lime[0], lime[1], lime[2], mark_a))
            hx = m / 2 - 0.045 * m
            d_hi = sd_round_rect(nx, ny, 0.5, 0.5, hx, hx, hx * 0.62)
            ring = (1.0 - smoothstep(0.0, 0.024 * m, abs(d_hi))) * 0.40 * mark_a
            col = over(col, (1.0, 1.0, 1.0, ring))
            ox = 0.5 - m / 2
            s = m

            def mp_fg(u, v):
                return (ox + u * s, ox + v * s)

            p0 = mp_fg(0.27, 0.28)
            p1 = mp_fg(0.50, 0.67)
            p2 = mp_fg(0.72, 0.28)
            half = s * 0.135 * 0.5
            d_v = min(
                sd_segment(nx, ny, p0[0], p0[1], p1[0], p1[1]),
                sd_segment(nx, ny, p1[0], p1[1], p2[0], p2[1]),
            ) - half
            v_a = (1.0 - smoothstep(-0.004, 0.004, d_v)) * mark_a
            col = over(col, (INK[0], INK[1], INK[2], v_a))
            sp = mp_fg(0.74, 0.225)
            d_sp = math.hypot(nx - sp[0], ny - sp[1]) - s * 0.052
            sp_a = (1.0 - smoothstep(-0.004, 0.004, d_sp)) * mark_a
            col = over(col, (INK[0], INK[1], INK[2], sp_a))
        return col

    if rounded:
        # Rounded tile (transparent outside).
        d_tile = sd_round_rect(nx, ny, 0.5, 0.5, 0.5, 0.5, 0.235)
        tile_a = 1.0 - smoothstep(-0.004, 0.004, d_tile)
    else:
        tile_a = 1.0

    if tile_a > 0:
        # Dark diagonal gradient background.
        t = clamp01((nx + ny) * 0.5)
        bg = mix(BG_TOP, BG_BOTTOM, t)
        # Ambient lime glow behind the mark.
        gd = math.hypot(nx - 0.54, ny - 0.58)
        glow = (1.0 - smoothstep(0.0, 0.62, gd)) ** 2
        bg = mix(bg, (0.34, 0.46, 0.12), glow * 0.42)
        col = (bg[0], bg[1], bg[2], tile_a)

        if rounded:
            # Subtle inner highlight stroke.
            d_in = sd_round_rect(nx, ny, 0.5, 0.5, 0.5 - 0.018, 0.5 - 0.018, 0.222)
            ring = (1.0 - smoothstep(0.0, 0.012, abs(d_in))) * 0.10
            col = over(col, (1.0, 1.0, 1.0, ring * tile_a))

    # Lime squircle (centred, ~64% of canvas).
    m = 0.66
    d_mark = sd_round_rect(nx, ny, 0.5, 0.5, m / 2, m / 2, m * 0.30)
    mark_a = 1.0 - smoothstep(-0.006, 0.006, d_mark)
    if mark_a > 0:
        # Drop glow under the mark.
        if tile_a > 0:
            gd2 = max(d_mark, 0.0)
            halo = (1.0 - smoothstep(0.0, 0.10, gd2)) * 0.32 * tile_a
            col = over(col, (LIME[0], LIME[1], LIME[2], halo * (1.0 if col[3] > 0 else 0.0)))
        # Gradient from top-left to bottom-right.
        gt = clamp01(((nx - (0.5 - m / 2)) + (ny - (0.5 - m / 2))) / (2 * m))
        lime = mix(LIME_LIGHT, LIME, clamp01(gt * 2)) if gt < 0.5 else mix(LIME, LIME_DEEP, clamp01((gt - 0.5) * 2))
        col = over(col, (lime[0], lime[1], lime[2], mark_a))
        # Inner white highlight ring.
        hx = m / 2 - 0.045 * m
        d_hi = sd_round_rect(nx, ny, 0.5, 0.5, hx, hx, hx * 0.62)
        ring = (1.0 - smoothstep(0.0, 0.024 * m, abs(d_hi))) * 0.40 * mark_a
        col = over(col, (1.0, 1.0, 1.0, ring))

        # Chevron "V" mapped into the mark box.
        ox = 0.5 - m / 2
        s = m

        def mp(u, v):
            return (ox + u * s, ox + v * s)

        p0 = mp(0.27, 0.28)
        p1 = mp(0.50, 0.67)
        p2 = mp(0.72, 0.28)
        half = s * 0.135 * 0.5
        d_v = min(
            sd_segment(nx, ny, p0[0], p0[1], p1[0], p1[1]),
            sd_segment(nx, ny, p1[0], p1[1], p2[0], p2[1]),
        ) - half
        v_a = (1.0 - smoothstep(-0.006, 0.006, d_v)) * mark_a
        col = over(col, (INK[0], INK[1], INK[2], v_a))

        # Accent spark.
        sp = mp(0.74, 0.225)
        d_sp = math.hypot(nx - sp[0], ny - sp[1]) - s * 0.052
        sp_a = (1.0 - smoothstep(-0.006, 0.006, d_sp)) * mark_a
        col = over(col, (INK[0], INK[1], INK[2], sp_a))

    return col


def render(size, rounded, ss=None, foreground=False):
    if ss is None:
        ss = 3 if size <= 128 else (2 if size <= 512 else 1)
    inv = 1.0 / size
    step = inv / ss
    offset = step * 0.5
    pixels = bytearray()
    for y in range(size):
        pixels.append(0)  # PNG filter type 0
        base_y = y * inv
        for x in range(size):
            base_x = x * inv
            r = g = b = a = 0.0
            for sy in range(ss):
                ny = base_y + offset + sy * step
                for sx in range(ss):
                    nx = base_x + offset + sx * step
                    c = shade(nx, ny, rounded, foreground=foreground)
                    r += c[0] * c[3]
                    g += c[1] * c[3]
                    b += c[2] * c[3]
                    a += c[3]
            n = ss * ss
            alpha = a / n
            if alpha <= 0.0005:
                pixels.extend((0, 0, 0, 0))
            else:
                pixels.extend((
                    int(clamp01(r / a) * 255 + 0.5),
                    int(clamp01(g / a) * 255 + 0.5),
                    int(clamp01(b / a) * 255 + 0.5),
                    int(clamp01(alpha) * 255 + 0.5),
                ))
    return bytes(pixels)


def write_png(path, size, rounded, foreground=False):
    raw = render(size, rounded, foreground=foreground)
    os.makedirs(os.path.dirname(path), exist_ok=True)

    def chunk(tag, data):
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    ihdr = struct.pack(">IIBBBBB", size, size, 8, 6, 0, 0, 0)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b"")
    with open(path, "wb") as f:
        f.write(png)


def main():
    # Android legacy launcher icons (rounded tile, transparent corners).
    android = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }
    for folder, size in android.items():
        out = os.path.join(ANDROID_RES, folder, "ic_launcher.png")
        write_png(out, size, rounded=True)
        print("wrote", os.path.relpath(out, ROOT), size)

    # Android adaptive icon foreground layers (108dp canvas at each density).
    adaptive_densities = {
        "mipmap-mdpi": 108,
        "mipmap-hdpi": 162,
        "mipmap-xhdpi": 216,
        "mipmap-xxhdpi": 324,
        "mipmap-xxxhdpi": 432,
    }
    for folder, size in adaptive_densities.items():
        out = os.path.join(ANDROID_RES, folder, "ic_launcher_foreground.png")
        write_png(out, size, rounded=False, foreground=True)
        print("wrote", os.path.relpath(out, ROOT), size)

    # Adaptive icon descriptor (background is a gradient drawable).
    anydpi = os.path.join(ANDROID_RES, "mipmap-anydpi-v26")
    os.makedirs(anydpi, exist_ok=True)
    adaptive_xml = os.path.join(anydpi, "ic_launcher.xml")
    with open(adaptive_xml, "w", encoding="utf-8", newline="\n") as f:
        f.write(
            '<?xml version="1.0" encoding="utf-8"?>\n'
            '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
            '    <background android:drawable="@drawable/ic_launcher_background" />\n'
            '    <foreground android:drawable="@mipmap/ic_launcher_foreground" />\n'
            '</adaptive-icon>\n'
        )
    print("wrote", os.path.relpath(adaptive_xml, ROOT))

    # Play Store listing icon (512x512, opaque, full-bleed — Play applies its own mask).
    store_icon = os.path.join(ROOT, "store", "play", "icon-512.png")
    write_png(store_icon, 512, rounded=False)
    print("wrote", os.path.relpath(store_icon, ROOT), 512)

    # iOS app icons (opaque square, the OS applies its own mask).
    contents_path = os.path.join(IOS_ICONS, "Contents.json")
    if os.path.exists(contents_path):
        with open(contents_path, "r", encoding="utf-8") as f:
            contents = json.load(f)
        done = set()
        for image in contents.get("images", []):
            name = image.get("filename")
            base = image.get("size", "1024x1024").split("x")[0]
            scale = image.get("scale", "1x").rstrip("x")
            if not name or name in done:
                continue
            done.add(name)
            size = int(round(float(base) * float(scale)))
            out = os.path.join(IOS_ICONS, name)
            write_png(out, size, rounded=False)
            print("wrote", os.path.relpath(out, ROOT), size)


if __name__ == "__main__":
    main()
