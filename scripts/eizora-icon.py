#!/usr/bin/env python3
"""Generate the Eizora Studio launcher icons (stdlib only, no Pillow).

Blue gradient with a white E whose middle stroke is a play/forward arrow,
plus a small sparkle. Run from the repo root; writes the master icon, the
Android launcher mipmaps and the adaptive-icon layers.
"""
import struct
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def write_png(path, size, pixels):
    raw = b"".join(b"\x00" + pixels[y * size * 4:(y + 1) * size * 4] for y in range(size))

    def chunk(kind, data):
        return (struct.pack(">I", len(data)) + kind + data
                + struct.pack(">I", zlib.crc32(kind + data) & 0xFFFFFFFF))

    png = (b"\x89PNG\r\n\x1a\n"
           + chunk(b"IHDR", struct.pack(">IIBBBBB", size, size, 8, 6, 0, 0, 0))
           + chunk(b"IDAT", zlib.compress(raw, 9))
           + chunk(b"IEND", b""))
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(png)


def in_polygon(x, y, poly):
    inside = False
    j = len(poly) - 1
    for i in range(len(poly)):
        xi, yi = poly[i]
        xj, yj = poly[j]
        if (yi > y) != (yj > y) and x < (xj - xi) * (y - yi) / (yj - yi) + xi:
            inside = not inside
        j = i
    return inside


# White shapes in unit coordinates: the E bars, the arrow head, the sparkle.
RECTS = [
    (0.185, 0.205, 0.295, 0.805),   # vertical bar
    (0.185, 0.205, 0.700, 0.315),   # top bar
    (0.185, 0.450, 0.640, 0.560),   # middle bar (arrow shaft)
    (0.185, 0.695, 0.700, 0.805),   # bottom bar
]
POLYS = [
    [(0.640, 0.365), (0.820, 0.505), (0.640, 0.645)],  # arrow head
    [(0.785, 0.140), (0.805, 0.195), (0.860, 0.215), (0.805, 0.235),
     (0.785, 0.290), (0.765, 0.235), (0.710, 0.215), (0.765, 0.195)],  # sparkle
]


def is_white(u, v):
    for x0, y0, x1, y1 in RECTS:
        if x0 <= u <= x1 and y0 <= v <= y1:
            return True
    return any(in_polygon(u, v, p) for p in POLYS)


def render(size, mode):
    """mode: 'full' gradient+white, 'foreground' white on transparent,
    'background' gradient only."""
    px = bytearray(size * size * 4)
    for y in range(size):
        v = (y + 0.5) / size
        for x in range(size):
            u = (x + 0.5) / size
            i = (y * size + x) * 4
            if mode != "background" and is_white(u, v):
                px[i:i + 4] = b"\xff\xff\xff\xff"
            elif mode == "foreground":
                px[i:i + 4] = b"\xff\xff\xff\x00"
            else:
                t = (u + v) / 2
                px[i] = 0
                px[i + 1] = int(140 - 69 * t)
                px[i + 2] = 255
                px[i + 3] = 255
    return bytes(px)


def main():
    master = render(1024, "full")
    write_png(ROOT / "Drift_icon.png", 1024, master)
    write_png(ROOT / "EizoraStudio_icon.png", 1024, master)
    for folder, size in [("mdpi", 48), ("hdpi", 72), ("xhdpi", 96),
                         ("xxhdpi", 144), ("xxxhdpi", 192)]:
        img = render(size, "full")
        write_png(ROOT / f"android/res/mipmap-{folder}/ic_launcher.png", size, img)
        write_png(ROOT / f"android/res/mipmap-{folder}/ic_launcher_round.png", size, img)
    write_png(ROOT / "android/res/drawable/ic_launcher_background.png", 432,
              render(432, "background"))
    fg = render(432, "foreground")
    write_png(ROOT / "android/res/drawable/ic_launcher_foreground.png", 432, fg)
    write_png(ROOT / "android/res/drawable/ic_launcher_monochrome.png", 432, fg)
    print("Eizora Studio icons written")


if __name__ == "__main__":
    main()
